import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small live preview so the user can see that video is actually recording.
class CameraPreviewCard extends StatelessWidget {
  const CameraPreviewCard({
    super.key,
    required this.controller,
    required this.recording,
  });

  final CameraController? controller;
  final bool recording;

  @override
  Widget build(BuildContext context) {
    final CameraController? cam = controller;
    return Container(
      width: 108,
      height: 148,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.red.withOpacity(0.4), width: 2),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (cam != null && cam.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: cam.value.previewSize?.height ?? 240,
                height: cam.value.previewSize?.width ?? 320,
                child: CameraPreview(cam),
              ),
            )
          else
            const Center(
              child: Icon(Icons.videocam_off_outlined, color: Colors.white54),
            ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: recording ? AppColors.red : Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    recording ? 'REC' : 'OFF',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
