import 'dart:async';
import 'dart:io';

import 'package:record/record.dart';

import 'storage_paths.dart';

/// Continuous audio recording split into fixed length chunks.
///
/// The recorder is never paused: when a chunk window ends the current file
/// is closed and the next one is opened immediately, so audio between two
/// chunks is only the few milliseconds the file switch takes.
class AudioRecordingService {
  AudioRecordingService();

  final AudioRecorder _recorder = AudioRecorder();
  Timer? _chunkTimer;
  Directory? _directory;
  bool _active = false;
  bool _switching = false;
  int _chunkIndex = 0;
  String? _currentPath;
  Duration _chunkLength = const Duration(minutes: 2);

  void Function(String path, int index)? onChunkSaved;
  void Function(String message)? onError;

  bool get isRecording => _active;
  int get savedChunks => _chunkIndex;
  String? get currentPath => _currentPath;
  Duration get chunkLength => _chunkLength;

  Future<void> start({
    required Duration chunkLength,
    void Function(String path, int index)? onChunkSaved,
    void Function(String message)? onError,
  }) async {
    if (_active) return;

    _chunkLength = chunkLength;
    this.onChunkSaved = onChunkSaved;
    this.onError = onError;

    if (!await _recorder.hasPermission()) {
      throw StateError('Microphone permission is not granted.');
    }

    _directory = await StoragePaths.audioDir();
    _chunkIndex = 0;
    _active = true;

    await _openChunk();

    _chunkTimer = Timer.periodic(_chunkLength, (_) => _rotateChunk());
  }

  Future<void> _openChunk() async {
    final Directory dir = _directory!;
    final String name =
        'SOS_audio_${StoragePaths.stamp()}_${(_chunkIndex + 1).toString().padLeft(3, '0')}.m4a';
    final String path = '${dir.path}/$name';
    _currentPath = path;
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: path,
    );
  }

  Future<void> _rotateChunk() async {
    if (!_active || _switching) return;
    _switching = true;
    try {
      final String? finished = await _recorder.stop();
      if (finished != null) {
        _chunkIndex++;
        onChunkSaved?.call(finished, _chunkIndex);
      }
      // Keep recording straight away, without waiting for the next window.
      if (_active) await _openChunk();
    } catch (e) {
      onError?.call('Could not rotate the audio chunk: $e');
    } finally {
      _switching = false;
    }
  }

  /// Stops for good and saves the last partial chunk.
  Future<String?> stop() async {
    if (!_active) return null;
    _active = false;
    _chunkTimer?.cancel();
    _chunkTimer = null;

    // Wait for an in-flight chunk switch, otherwise two stop() calls race.
    int guard = 0;
    while (_switching && guard < 50) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      guard++;
    }

    String? path;
    try {
      path = await _recorder.stop();
    } catch (e) {
      onError?.call('Could not close the last audio file: $e');
    }
    if (path != null) {
      _chunkIndex++;
      onChunkSaved?.call(path, _chunkIndex);
    }
    _currentPath = null;
    return path;
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
  }
}
