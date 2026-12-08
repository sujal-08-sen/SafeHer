import 'package:url_launcher/url_launcher.dart';

/// Opens the last captured SOS fix in Google Maps.
///
/// The link is the same one that goes out in the emergency SMS, so what the
/// user sees on screen and what the contacts receive point at one place.
class MapLauncher {
  const MapLauncher._();

  static Uri uriFor(double latitude, double longitude) => Uri.parse(
        'https://www.google.com/maps/search/?api=1&query='
        '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}',
      );

  /// Returns false when no Maps app or browser could take the link, so the
  /// caller can show a message instead of failing silently.
  static Future<bool> open(double latitude, double longitude) async {
    try {
      return await launchUrl(
        uriFor(latitude, longitude),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
