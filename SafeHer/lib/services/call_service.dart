import 'native_bridge.dart';

class CallService {
  const CallService._();

  /// Dials the number straight away. If Android refuses ACTION_CALL
  /// (permission revoked, dual-SIM edge case), the error is returned so
  /// the SOS screen can show it instead of failing silently.
  static Future<bool> directCall(String number) =>
      NativeBridge.directCall(number.trim());
}
