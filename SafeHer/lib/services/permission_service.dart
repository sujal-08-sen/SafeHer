import 'package:permission_handler/permission_handler.dart';

class PermissionEntry {
  const PermissionEntry({
    required this.permission,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.critical = true,
  });

  final Permission permission;
  final String title;
  final String subtitle;
  final String icon;
  final bool critical;
}

class PermissionService {
  const PermissionService._();

  static const List<PermissionEntry> entries = <PermissionEntry>[
    PermissionEntry(
      permission: Permission.location,
      title: 'Location',
      subtitle: 'Shares a live Google Maps link in the SOS SMS.',
      icon: 'location',
    ),
    PermissionEntry(
      permission: Permission.sms,
      title: 'SMS',
      subtitle: 'Sends the emergency message to your contacts.',
      icon: 'sms',
    ),
    PermissionEntry(
      permission: Permission.phone,
      title: 'Phone',
      subtitle: 'Calls your first emergency contact automatically.',
      icon: 'phone',
    ),
    PermissionEntry(
      permission: Permission.camera,
      title: 'Camera',
      subtitle: 'Records video from the rear camera during an SOS.',
      icon: 'camera',
    ),
    PermissionEntry(
      permission: Permission.microphone,
      title: 'Microphone',
      subtitle: 'Records audio continuously in 2 minute chunks.',
      icon: 'mic',
    ),
    PermissionEntry(
      permission: Permission.storage,
      title: 'Storage',
      subtitle: 'Keeps the recordings on the device.',
      icon: 'storage',
      critical: false,
    ),
    PermissionEntry(
      permission: Permission.notification,
      title: 'Notifications',
      subtitle: 'Shows the SOS status while the app is in the background.',
      icon: 'bell',
      critical: false,
    ),
  ];

  /// Asks for everything, one at a time, so a denial on one permission
  /// does not block the next prompt.
  static Future<Map<Permission, PermissionStatus>> requestAll() async {
    final Map<Permission, PermissionStatus> statuses =
        <Permission, PermissionStatus>{};
    for (final PermissionEntry entry in entries) {
      try {
        statuses[entry.permission] = await entry.permission.request();
      } catch (_) {
        statuses[entry.permission] = PermissionStatus.denied;
      }
    }
    return statuses;
  }

  static bool allCriticalGranted(Map<Permission, PermissionStatus> statuses) {
    return entries
        .where((e) => e.critical)
        .every((e) => statuses[e.permission]?.isGranted ?? false);
  }

  static Future<bool> openSettings() => openAppSettings();
}
