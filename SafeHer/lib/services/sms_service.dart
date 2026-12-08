import 'native_bridge.dart';

class SmsResult {
  const SmsResult({required this.sent, required this.failed});

  final List<String> sent;
  final Map<String, String> failed;

  int get attempted => sent.length + failed.length;

  bool get isSuccess => failed.isEmpty && sent.isNotEmpty;
}

class SmsService {
  const SmsService._();

  /// Sends the emergency SMS to every number. One failing number never
  /// stops the rest, so the remaining contacts still get the alert.
  static Future<SmsResult> sendToAll(
    List<String> numbers,
    String message,
  ) async {
    final List<String> sent = <String>[];
    final Map<String, String> failed = <String, String>{};

    for (final String raw in numbers) {
      final String number = raw.trim();
      if (number.isEmpty) continue;
      try {
        final bool ok =
            await NativeBridge.sendSms(number: number, message: message);
        if (ok) {
          sent.add(number);
        } else {
          failed[number] = 'The device rejected the message.';
        }
      } on NativeActionException catch (e) {
        failed[number] = e.message;
      } catch (e) {
        failed[number] = e.toString();
      }
    }

    return SmsResult(sent: sent, failed: failed);
  }
}
