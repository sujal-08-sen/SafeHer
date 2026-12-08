import 'dart:io';

import 'package:camera/camera.dart';

/// Rear camera recording for the duration of the emergency.
///
/// The live [controller] is exposed so the home screen can show a small
/// preview while recording — some Android devices need a rendered surface
/// before the camera keeps producing frames.
class VideoRecorderService {
  VideoRecorderService();

  CameraController? _controller;
  bool _recording = false;
  String? _lastPath;
  List<CameraDescription> _cameras = <CameraDescription>[];

  void Function()? onPreviewReady;
  void Function(String message)? onError;

  CameraController? get controller => _controller;
  bool get isRecording => _recording;
  String? get lastPath => _lastPath;

  Future<void> start({
    void Function()? onPreviewReady,
    void Function(String message)? onError,
  }) async {
    if (_recording) return;
    this.onPreviewReady = onPreviewReady;
    this.onError = onError;

    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      throw StateError('No camera found on this device.');
    }
    final CameraDescription rear = _cameras.firstWhere(
      (CameraDescription c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras.first,
    );

    final CameraController controller = CameraController(
      rear,
      ResolutionPreset.medium,
      // Audio is captured by AudioRecordingService; keeping it off here
      // avoids two recorders fighting over the microphone.
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    await controller.initialize();
    _controller = controller;

    if (!controller.value.isInitialized) {
      throw StateError('The camera did not start.');
    }

    await controller.startVideoRecording();
    _recording = true;
    onPreviewReady?.call();
  }

  Future<String?> stop() async {
    final CameraController? controller = _controller;
    if (controller == null) return null;

    String? path = _lastPath;
    if (_recording) {
      try {
        final XFile file = await controller.stopVideoRecording();
        path = file.path;
        _lastPath = path;
      } catch (e) {
        onError?.call('Could not save the video: $e');
      }
      _recording = false;
    }

    try {
      await controller.dispose();
    } catch (_) {
      // Disposing an already released camera is harmless.
    }
    _controller = null;
    return path;
  }

  Future<void> dispose() async {
    await stop();
  }

  /// Rough byte size of the recorded file, for the status card.
  static Future<String> readableSize(String? path) async {
    if (path == null) return '-';
    try {
      final int bytes = await File(path).length();
      if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(0)} KB';
      }
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } catch (_) {
      return '-';
    }
  }
}
