import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../services/permission_service.dart';
import '../services/storage_paths.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/section_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _refreshKey = 0;

  void _snack(String message, {Color color = AppColors.ink}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _clearRecordings() async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete all recordings?'),
        content: const Text(
          'Every audio chunk and video saved by SafeHer will be removed from '
          'this phone. This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final int removed = await StoragePaths.clearRecordings();
    if (!mounted) return;
    setState(() => _refreshKey++);
    _snack('$removed file(s) deleted');
  }

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.blush,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: <Widget>[
          SectionCard(
            title: 'SOS sequence',
            subtitle: 'Everything here fires automatically after the countdown.',
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: <Widget>[
                _SettingSwitch(
                  title: 'Emergency SMS',
                  subtitle: 'Sends your details and live location to contacts.',
                  value: settings.smsEnabled,
                  onChanged: settings.setSmsEnabled,
                ),
                _SettingSwitch(
                  title: 'Audio recording',
                  subtitle: 'Continuous recording, saved in 2 minute chunks.',
                  value: settings.audioEnabled,
                  onChanged: settings.setAudioEnabled,
                ),
                _SettingSwitch(
                  title: 'Video recording',
                  subtitle: 'Records from the rear camera.',
                  value: settings.videoEnabled,
                  onChanged: settings.setVideoEnabled,
                ),
                _SettingSwitch(
                  title: 'Loud siren',
                  subtitle: 'Plays a looping alarm at full volume.',
                  value: settings.sirenEnabled,
                  onChanged: settings.setSirenEnabled,
                ),
                _SettingSwitch(
                  title: 'Auto call first contact',
                  subtitle: 'Dials your first personal contact after 3 seconds.',
                  value: settings.autoCallEnabled,
                  onChanged: settings.setAutoCallEnabled,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Countdown',
            subtitle: 'Time to cancel an accidental tap before help is called.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      '${settings.countdownSeconds} seconds',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.red,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      '3 - 10',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
                Slider(
                  value: settings.countdownSeconds.toDouble(),
                  min: 3,
                  max: 10,
                  divisions: 7,
                  label: '${settings.countdownSeconds}s',
                  activeColor: AppColors.red,
                  inactiveColor: AppColors.softPink,
                  onChanged: (double value) =>
                      settings.setCountdownSeconds(value.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Audio chunks',
            subtitle: 'Recording never stops between chunks — each window is '
                'closed and the next file opened immediately.',
            child: Row(
              children: <Widget>[
                const Icon(Icons.timer_outlined, size: 18, color: AppColors.red),
                const SizedBox(width: 10),
                Text(
                  'New file every ${settings.chunkMinutes} minutes',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Recordings on this phone',
            subtitle: 'Stored in the app folder, never uploaded anywhere.',
            trailing: TextButton(
              onPressed: _clearRecordings,
              child: const Text('Delete all'),
            ),
            child: FutureBuilder<List<File>>(
              key: ValueKey<int>(_refreshKey),
              future: StoragePaths.listRecordings(),
              builder: (BuildContext context,
                  AsyncSnapshot<List<File>> snapshot) {
                if (!snapshot.hasData) {
                  return const Text(
                    'Counting files...',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  );
                }
                final List<File> files = snapshot.data!;
                if (files.isEmpty) {
                  return const Text(
                    'No recordings yet.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${files.length} file(s) saved',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...files.take(4).map(
                          (File file) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              file.path.split('/').last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                    if (files.length > 4)
                      Text(
                        '+ ${files.length - 4} more',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Permissions',
            subtitle: 'Location, SMS, phone, camera, microphone, storage.',
            child: OutlinedButton.icon(
              onPressed: () => PermissionService.openSettings(),
              icon: const Icon(Icons.lock_open_rounded, size: 17),
              label: const Text('Open system permission settings'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                side: const BorderSide(color: AppColors.softPink),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const AppLogo(size: 22),
              const SizedBox(width: 8),
              Text(
                'SafeHer 1.0.0  ·  prototype build',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.muted.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          contentPadding: const EdgeInsets.symmetric(horizontal: 6),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
                fontSize: 11, color: AppColors.muted, height: 1.35),
          ),
        ),
        if (!isLast)
          const Divider(height: 1, indent: 6, endIndent: 6),
      ],
    );
  }
}
