import 'package:flutter/services.dart';

/// Anything that must reach Android directly (SMS + a real phone call)
/// goes through the small MethodChannel implemented in MainActivity.kt.
class NativeBridge {
  NativeBridge._();

  static const MethodChannel _channel = MethodChannel('com.safeher.app/native');

  /// Sends an SMS silently, in the background, without opening the
  /// messaging app. Requires the SEND_SMS permission at runtime.
  static Future<bool> sendSms({
    required String number,
    required String message,
  }) async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>(
        'sendSms',
        <String, dynamic>{'number': number, 'message': message},
      );
      return ok ?? false;
    } on PlatformException catch (e) {
      throw NativeActionException(e.message ?? 'SMS could not be sent.');
    } on MissingPluginException {
      throw NativeActionException('SMS is only supported on Android.');
    }
  }

  /// Places the call immediately (ACTION_CALL), it does not open the dialer.
  static Future<bool> directCall(String number) async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>(
        'directCall',
        <String, dynamic>{'number': number},
      );
      return ok ?? false;
    } on PlatformException catch (e) {
      throw NativeActionException(e.message ?? 'Call could not be placed.');
    } on MissingPluginException {
      throw NativeActionException('Calling is only supported on Android.');
    }
  }
}

class NativeActionException implements Exception {
  NativeActionException(this.message);

  final String message;

  @override
  String toString() => message;
}
