import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local, read-only browser protection. These credentials cannot issue
/// account, profile or timer commands on the legacy Focus bridge.
class BrowserFocusConnections {
  BrowserFocusConnections({
    required this.flavor,
    required this.preferences,
    required this.state,
    required this.changed,
    required this.returnToFocus,
  });

  final String flavor;
  final SharedPreferences? preferences;
  final Map<String, dynamic>? Function()? state;
  final void Function()? changed;
  final Future<void> Function()? returnToFocus;
  final _random = Random.secure();
  final _known = <String, Map<String, String>>{};
  final _peers = <WebSocket, _BrowserPeer>{};
  String? _invitation;
  DateTime? _invitationExpires;
  bool _closed = false;
  String get _key => 'focus.browserConnections.v1.$flavor';

  String _secret() => base64Url
      .encode(List.generate(32, (_) => _random.nextInt(256)))
      .replaceAll('=', '');

  void restore() {
    final saved = preferences?.getString(_key);
    if (saved == null) return;
    try {
      for (final e in (jsonDecode(saved) as Map).entries) {
        final credential = Map<String, String>.from(e.value as Map);
        if ([
          'token',
          'origin',
          'name',
          'profileId',
        ].every(credential.containsKey)) {
          _known[e.key as String] = credential;
        }
      }
    } on Object {
      _known.clear();
    }
  }

  Uri invite(int port) {
    _invitation = _secret();
    _invitationExpires = DateTime.now().add(const Duration(minutes: 10));
    return Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: port,
      path: '/browser/setup',
      fragment: _invitation,
    );
  }

  List<({String name, bool applied})> get browsers {
    final peers = _peers.values.where((p) => p.authenticated);
    final results = <({String name, bool applied})>[];
    for (final peer in peers) {
      final name = peer.credential!['name']!;
      final multiple = _known.values.where((c) => c['name'] == name).length > 1;
      final label = multiple
          ? '$name · ${peer.credential!['profileId']!.substring(0, 6)}'
          : name;
      results.add((
        name: label,
        applied: peer.ack == peer.revision && peer.applied,
      ));
    }
    return results;
  }

  static bool acceptsOrigin(String origin) => RegExp(
    r'^(?:chrome-extension://[a-p]{32}|(?:moz|safari-web)-extension://[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12})$',
  ).hasMatch(origin);

  Future<void> connect(HttpRequest request, int port, String origin) async {
    if (_closed ||
        state == null ||
        !acceptsOrigin(origin) ||
        !WebSocketTransformer.isUpgradeRequest(request) ||
        _peers.length >= 48) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }
    final socket = await WebSocketTransformer.upgrade(
      request,
      compression: CompressionOptions.compressionOff,
    );
    if (_closed) {
      await socket.close();
      return;
    }
    final peer = _BrowserPeer(socket);
    _peers[socket] = peer;
    socket.pingInterval = const Duration(seconds: 25);
    final deadline = Timer(const Duration(seconds: 8), () {
      if (!peer.authenticated) unawaited(socket.close());
    });
    try {
      await for (final data in socket) {
        if (_closed || data is! String || data.length > 2048) break;
        final message = jsonDecode(data);
        if (message is! Map<String, dynamic>) break;
        if (!peer.authenticated) {
          if (!await _handshake(peer, message, origin, port)) break;
        } else {
          switch (message['type']) {
            case 'ping':
              peer.send({'type': 'pong'});
            case 'ack':
              if (message['revision'] == peer.revision &&
                  message['applied'] is bool) {
                final applied = message['applied'] == true && peer.active;
                final update =
                    peer.ack != peer.revision || peer.applied != applied;
                peer.ack = peer.revision;
                peer.applied = applied;
                if (update) changed?.call();
              }
            case 'return':
              if (peer.active) await returnToFocus?.call();
            default:
              return;
          }
        }
      }
    } on Object {
      // A closed or malformed client cannot interrupt other profiles.
    } finally {
      deadline.cancel();
      _peers.remove(socket);
      unawaited(socket.close().catchError((Object _) {}));
      if (peer.authenticated && !_closed) changed?.call();
    }
  }

  Future<bool> _handshake(
    _BrowserPeer p,
    Map<String, dynamic> m,
    String origin,
    int port,
  ) async {
    switch (m['type']) {
      case 'pair':
        final secret = m['secret'], name = m['name'], id = m['profileId'];
        if (_invitation == null ||
            !DateTime.now().isBefore(_invitationExpires!) ||
            secret is! String ||
            !_same(secret, _invitation!) ||
            !const ['Chrome', 'Edge', 'Firefox', 'Safari'].contains(name) ||
            id is! String ||
            !RegExp(r'^[a-fA-F0-9-]{36}$').hasMatch(id)) {
          return false;
        }
        _invitation = null;
        final token = _secret(),
            client = sha256.convert(utf8.encode(token)).toString();
        final credentials = {
          'token': token,
          'name': name as String,
          'profileId': id,
          'origin': origin,
        };
        final updated = Map.of(_known)
          ..removeWhere((_, c) => c['profileId'] == id && c['origin'] == origin)
          ..[client] = credentials;
        if (preferences != null &&
            !await preferences!.setString(_key, jsonEncode(updated))) {
          return false;
        }
        if (_closed) return false;
        _known
          ..clear()
          ..addAll(updated);
        p.send({
          'type': 'paired',
          'token': token,
          'flavor': flavor,
          'port': port,
        });
        return true;
      case 'hello':
        final c = _known[m['clientId']], challenge = m['challenge'];
        if (c == null ||
            c['origin'] != origin ||
            challenge is! String ||
            !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(challenge)) {
          return false;
        }
        p.credential = c;
        final nonce = _secret();
        String proof(String role) => Hmac(sha256, utf8.encode(c['token']!))
            .convert(utf8.encode(jsonEncode([role, challenge, nonce, port])))
            .toString();
        p.expectedProof = proof('client');
        p.send({'type': 'proof', 'challenge': nonce, 'proof': proof('server')});
        return true;
      case 'auth':
        final proof = m['proof'];
        if (p.expectedProof == null ||
            proof is! String ||
            !_same(proof, p.expectedProof!)) {
          return false;
        }
        p.expectedProof = null;
        p.authenticated = true;
        for (final other in _peers.values.toList()) {
          if (other != p &&
              other.authenticated &&
              other.credential == p.credential) {
            unawaited(other.socket.close());
          }
        }
        _deliver(p, state?.call());
        changed?.call();
        return true;
      default:
        return false;
    }
  }

  static bool _same(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  void notify() {
    if (_closed || !_peers.values.any((p) => p.authenticated)) return;
    final snapshot = state?.call();
    for (final p in _peers.values.where((p) => p.authenticated)) {
      _deliver(p, snapshot);
    }
  }

  void _deliver(_BrowserPeer p, Map<String, dynamic>? snapshot) {
    final signature = Map<String, dynamic>.of(snapshot ?? const {});
    signature.remove('remainingSeconds');
    final expiry = DateTime.tryParse('${signature.remove('expiresAt')}');
    final key = jsonEncode(signature);
    final difference = expiry != null && p.lastExpiry != null
        ? expiry.difference(p.lastExpiry!)
        : null;
    // Offline pause leases slide forward with the local clock. Renew them
    // periodically without reinstalling browser rules every timer tick.
    if (p.signature == key &&
        (expiry == p.lastExpiry ||
            (snapshot?['status'] == 'paused' &&
                difference != null &&
                !difference.isNegative &&
                difference < const Duration(seconds: 30)))) {
      return;
    }
    p.signature = key;
    p.lastExpiry = expiry;
    p.active = snapshot != null;
    p.revision++;
    p.send({'type': 'state', 'revision': p.revision, 'protection': snapshot});
    if (p.ack != null) changed?.call();
  }

  void close() {
    _closed = true;
    _invitation = null;
    for (final peer in _peers.values.toList()) {
      if (peer.authenticated) {
        peer.send({
          'type': 'state',
          'revision': ++peer.revision,
          'protection': null,
        });
      }
      unawaited(peer.socket.close().catchError((Object _) {}));
    }
  }
}

class _BrowserPeer {
  _BrowserPeer(this.socket);
  final WebSocket socket;
  Map<String, String>? credential;
  String? expectedProof, signature;
  DateTime? lastExpiry;
  int revision = 0;
  int? ack;
  bool authenticated = false, active = false, applied = false;
  void send(Map<String, dynamic> data) {
    if (socket.readyState == WebSocket.open) socket.add(jsonEncode(data));
  }
}
