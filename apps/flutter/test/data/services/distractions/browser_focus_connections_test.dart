import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoist/data/services/distractions/focus_bridge_io.dart';

void main() {
  test(
    'browser invitation, mutually verified state, revision acknowledgement and release',
    () async {
      Map<String, dynamic>? snapshot;
      final returned = Completer<void>();
      final bridge = FocusBridge(
        owner: 'local',
        flavor: 'development',
        listenPort: 0,
        state: () async => {},
        command: (_) async => {},
        browserState: () => snapshot,
        returnToFocus: () async => returned.complete(),
      );
      await bridge.start();
      addTearDown(bridge.dispose);
      final invite = bridge.browserSetup();
      final socket = await WebSocket.connect(
        'ws://127.0.0.1:${bridge.port}/browser/connect',
        headers: {
          'origin': 'moz-extension://40000000-aaaa-4000-9000-000000000001',
        },
      );
      addTearDown(socket.close);
      final stream = StreamIterator(socket);
      Future<Map> next() async {
        expect(
          await stream.moveNext().timeout(const Duration(seconds: 2)),
          isTrue,
        );
        return jsonDecode(stream.current as String) as Map;
      }

      void send(Map m) => socket.add(jsonEncode(m));
      send({
        'type': 'pair',
        'secret': invite.fragment,
        'name': 'Firefox',
        'profileId': '10000000-0000-4000-9000-000000000000',
      });
      final paired = await next();
      expect(paired['type'], 'paired');
      final key = utf8.encode(paired['token'] as String);
      final challenge = base64UrlEncode(List.filled(32, 7)).replaceAll('=', '');
      send({
        'type': 'hello',
        'clientId': sha256.convert(key).toString(),
        'challenge': challenge,
      });
      final proof = await next();
      String mac(String role) => Hmac(sha256, key)
          .convert(
            utf8.encode(
              jsonEncode([role, challenge, proof['challenge'], bridge.port]),
            ),
          )
          .toString();
      expect(proof['proof'], mac('server'));
      send({'type': 'auth', 'proof': mac('client')});
      final idle = await next();
      expect(idle['protection'], isNull);
      expect(bridge.connectedBrowsers.single.applied, isFalse);
      snapshot = {
        'status': 'running',
        'remainingSeconds': 60,
        'expiresAt': '2030-01-01T12:01:00Z',
      };
      bridge.notifyBrowsers();
      final active = await next();
      expect(active['protection'], snapshot);
      send({'type': 'ack', 'revision': idle['revision'], 'applied': true});
      send({'type': 'ping'});
      expect((await next())['type'], 'pong');
      expect(bridge.connectedBrowsers.single.applied, isFalse);
      send({'type': 'ack', 'revision': active['revision'], 'applied': true});
      send({'type': 'return'});
      await returned.future.timeout(const Duration(seconds: 2));
      expect(bridge.connectedBrowsers.single, (name: 'Firefox', applied: true));
      snapshot = null;
      bridge.notifyBrowsers();
      expect((await next())['protection'], isNull);
      expect(bridge.connectedBrowsers.single.applied, isFalse);
      await stream.cancel();
    },
  );

  test(
    'the local setup page keeps the invitation out of HTTP responses',
    () async {
      final bridge = FocusBridge(
        owner: 'local',
        flavor: 'production',
        listenPort: 0,
        state: () async => {},
        command: (_) async => {},
        browserState: () => null,
      );
      await bridge.start();
      addTearDown(bridge.dispose);
      final invite = bridge.browserSetup();
      final http = HttpClient();
      addTearDown(http.close);
      final request = await http.getUrl(invite.removeFragment());
      final response = await request.close();
      expect(response.statusCode, 200);
      expect(response.headers.value('Referrer-Policy'), 'no-referrer');
      expect(
        await response.transform(utf8.decoder).join(),
        isNot(contains(invite.fragment)),
      );
      expect(bridge.browserSetup().fragment, isNot(invite.fragment));
    },
  );
}
