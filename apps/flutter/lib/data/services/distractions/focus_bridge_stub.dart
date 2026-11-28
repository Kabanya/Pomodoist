import 'package:shared_preferences/shared_preferences.dart';

class FocusBridge {
  FocusBridge({
    required String owner,
    required String flavor,
    required Future<Map<String, dynamic>> Function() state,
    required Future<Map<String, dynamic>> Function(Map<String, dynamic>)
    command,
    SharedPreferences? preferences,
    int? listenPort,
    Map<String, dynamic>? Function()? browserState,
    void Function()? onBrowserChange,
    Future<void> Function()? returnToFocus,
  });
  Uri browserSetup() =>
      throw UnsupportedError('Desktop pairing is unavailable.');
  List<({String name, bool applied})> get connectedBrowsers => const [];
  void notifyBrowsers() {}
  int get port => 0;
  String? get pairingCode => null;
  String? error;
  String pair() => throw UnsupportedError('Desktop pairing is unavailable.');
  Future<void> start() async {}
  Future<void> revoke() async {}
  Future<void> dispose() async {}
}
