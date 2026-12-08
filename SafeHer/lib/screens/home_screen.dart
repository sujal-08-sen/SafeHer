import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/contacts_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/sos_provider.dart';
import '../services/map_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/camera_preview_card.dart';
import '../widgets/section_card.dart';
import '../widgets/sos_button.dart';
import '../widgets/status_pill.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  /// Opens the fix captured during the last SOS in Google Maps.
  static Future<void> _openLastLocation(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final bool opened = await MapLauncher.open(latitude, longitude);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No app on this phone can open Google Maps.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SosProvider sos = context.watch<SosProvider>();
    final ContactsProvider contacts = context.watch<ContactsProvider>();
    final ProfileProvider profile = context.watch<ProfileProvider>();

    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double buttonSize = math
              .min(constraints.maxWidth * 0.60, 246.0)
              .clamp(168.0, 246.0)
              .toDouble();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Header(onOpenSettings: onOpenSettings),
                const SizedBox(height: 22),
                Center(
                  child: SosButton(
                    status: sos.status,
                    secondsLeft: sos.secondsLeft,
                    size: buttonSize,
                    onTap: () => context.read<SosProvider>().handleSosTap(),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: StatusPill(
                    status: sos.status,
                    label: sos.status == SosStatus.active
                        ? 'Recording ${sos.elapsedText}'
                        : sos.statusLabel,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  sos.statusLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  sos.detail,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
                if (sos.lastError != null) ...<Widget>[
                  const SizedBox(height: 12),
                  _ErrorBanner(message: sos.lastError!),
                ],
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatTile(
                        icon: Icons.groups_rounded,
                        value: '${contacts.personalContacts.length}',
                        label: 'Contacts',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.location_on_rounded,
                        value: sos.locationText == null ? 'No fix' : 'Live',
                        label: 'Location',
                        onTap: sos.latitude == null || sos.longitude == null
                            ? null
                            : () => _openLastLocation(
                                  context,
                                  sos.latitude!,
                                  sos.longitude!,
                                ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        icon: Icons.graphic_eq_rounded,
                        value: '${sos.audioChunks}',
                        label: 'Audio files',
                      ),
                    ),
                  ],
                ),
                if (sos.isRecordingVideo || sos.isRecordingAudio) ...<Widget>[
                  const SizedBox(height: 14),
                  SectionCard(
                    title: 'Live capture',
                    subtitle: 'Recording stays on this phone and is saved to '
                        'the SafeHer folder.',
                    trailing: CameraPreviewCard(
                      controller: sos.videoService.controller,
                      recording: sos.isRecordingVideo,
                    ),
                    child: Column(
                      children: <Widget>[
                        _CaptureRow(
                          icon: Icons.mic_rounded,
                          label: 'Audio',
                          active: sos.isRecordingAudio,
                          detail: sos.isRecordingAudio
                              ? '${sos.audioChunks} chunk(s) saved'
                              : 'Not recording',
                        ),
                        const SizedBox(height: 10),
                        _CaptureRow(
                          icon: Icons.videocam_rounded,
                          label: 'Video',
                          active: sos.isRecordingVideo,
                          detail: sos.isRecordingVideo
                              ? 'Rear camera'
                              : 'Not recording',
                        ),
                      ],
                    ),
                  ),
                ],
                if (!profile.profile.isComplete) ...<Widget>[
                  const SizedBox(height: 14),
                  _SetupBanner(hasProfile: profile.profile.isEmpty),
                ],
                const SizedBox(height: 14),
                SectionCard(
                  title: 'Activity',
                  subtitle: 'What the app has done since it opened.',
                  trailing: sos.events.isEmpty
                      ? null
                      : TextButton(
                          onPressed: () => context.read<SosProvider>().clearEvents(),
                          child: const Text('Clear'),
                        ),
                  child: sos.events.isEmpty
                      ? const Text(
                          'Nothing yet. The SOS button is ready.',
                          style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                        )
                      : Column(
                          children: sos.events
                              .take(6)
                              .map((String event) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Container(
                                          margin: const EdgeInsets.only(top: 5),
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: AppColors.red,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            event,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.ink,
                                              height: 1.35,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const AppLogo(size: 42, showShadow: true),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'SafeHer',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Your safety, one tap away',
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        Material(
          color: Colors.white,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.line),
          ),
          child: IconButton(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined, color: AppColors.ink),
            tooltip: 'Settings',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _buildTile(),
    );
  }

  Widget _buildTile() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.red),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _CaptureRow extends StatelessWidget {
  const _CaptureRow({
    required this.icon,
    required this.label,
    required this.active,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final bool active;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: active ? AppColors.red : AppColors.muted),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const Spacer(),
        Text(
          detail,
          style: TextStyle(
            fontSize: 11.5,
            color: active ? AppColors.red : AppColors.muted,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.softPink,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.red.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 16, color: AppColors.deepRed),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.deepRed,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetupBanner extends StatelessWidget {
  const _SetupBanner({required this.hasProfile});

  final bool hasProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.info_outline, size: 18, color: AppColors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasProfile
                  ? 'Add your name, age, blood group and address so the SOS '
                      'SMS carries your details.'
                  : 'Your profile is missing a few details. Complete it from '
                      'the Profile tab for a better emergency SMS.',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
