import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/permission_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';

/// Asks for every permission on first launch. The app is only entered once
/// the critical ones are granted, or the user chooses to continue anyway.
class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key, required this.child});

  final Widget child;

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  bool _checking = true;
  bool _skipped = false;
  Map<Permission, PermissionStatus> _statuses =
      <Permission, PermissionStatus>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestAll());
  }

  Future<void> _requestAll() async {
    if (mounted) setState(() => _checking = true);
    final Map<Permission, PermissionStatus> statuses =
        await PermissionService.requestAll();
    if (!mounted) return;
    setState(() {
      _statuses = statuses;
      _checking = false;
    });
  }

  bool get _criticalGranted =>
      PermissionService.allCriticalGranted(_statuses);

  IconData _iconFor(String key) {
    switch (key) {
      case 'location':
        return Icons.location_on_rounded;
      case 'sms':
        return Icons.sms_rounded;
      case 'phone':
        return Icons.call_rounded;
      case 'camera':
        return Icons.photo_camera_rounded;
      case 'mic':
        return Icons.mic_rounded;
      case 'storage':
        return Icons.folder_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const AppLogo(size: 76, showShadow: true),
              const SizedBox(height: 18),
              const Text(
                'SafeHer',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 22),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Checking permissions...',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
    }

    if (_criticalGranted || _skipped) return widget.child;

    final bool permanent = _statuses.values
        .any((PermissionStatus s) => s.isPermanentlyDenied);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(child: AppLogo(size: 64, showShadow: true)),
              const SizedBox(height: 16),
              const Text(
                'Permissions SafeHer needs',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Each one powers a part of the emergency sequence. Nothing '
                'leaves your phone until you press SOS.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12.5, color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 20),
              ...PermissionService.entries.map((PermissionEntry entry) {
                final PermissionStatus status = _statuses[entry.permission] ??
                    PermissionStatus.denied;
                final bool granted = status.isGranted;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: granted ? AppColors.softPink : AppColors.blush,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _iconFor(entry.icon),
                          size: 18,
                          color: granted ? AppColors.red : AppColors.muted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(
                                  entry.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                if (!entry.critical) ...<Widget>[
                                  const SizedBox(width: 6),
                                  const Text(
                                    'optional',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.subtitle,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                  height: 1.35),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        granted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: granted ? AppColors.success : AppColors.muted,
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _requestAll,
                child: const Text('Allow all permissions'),
              ),
              const SizedBox(height: 8),
              if (permanent)
                TextButton(
                  onPressed: () async {
                    await PermissionService.openSettings();
                    if (mounted) _requestAll();
                  },
                  child: const Text('Open app settings'),
                ),
              TextButton(
                onPressed: () => setState(() => _skipped = true),
                child: const Text('Continue without permissions'),
              ),
              const Text(
                'SMS, calling and recording will not work until the '
                'permissions are granted.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
