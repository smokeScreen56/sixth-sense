import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter_audio_capture/flutter_audio_capture.dart';
import '../models/sound_event.dart';

class AudioChunk {
  final List<double> samples;
  final int sampleRate;
  AudioChunk(this.samples, this.sampleRate);
}

class InferenceResult {
  final String label;
  final double confidence;
  final double amplitude;
  InferenceResult(this.label, this.confidence, this.amplitude);
}

class IsolateInitData {
  final SendPort mainSendPort;
  final Uint8List modelBytes;
  final List<String> labels;
  IsolateInitData(this.mainSendPort, this.modelBytes, this.labels);
}

void mlIsolateEntry(IsolateInitData initData) {
  final ReceivePort mlReceivePort = ReceivePort();
  initData.mainSendPort.send(mlReceivePort.sendPort);

  final interpreter = Interpreter.fromBuffer(initData.modelBytes);
  final labels = initData.labels;

  mlReceivePort.listen((dynamic message) {
    if (message is AudioChunk) {
      try {
        final result = _runInference(message, interpreter, labels);
        initData.mainSendPort.send(result);
      } catch (e) {
        debugPrint('Inference error: $e');
      }
    }
  });
}

InferenceResult _runInference(
    AudioChunk chunk,
    Interpreter interpreter,
    List<String> labels,
    ) {
  final rms = sqrt(
    chunk.samples.map((s) => s * s).reduce((a, b) => a + b) /
        chunk.samples.length,
  );
  final amplitude = (rms * 10).clamp(0.0, 1.0);

  final input = [chunk.samples.map((e) => e.toDouble()).toList()];
  final output = [List<double>.filled(521, 0.0)];

  interpreter.run(input, output);

  final scores = output[0];
  final topIdx = scores.indexOf(scores.reduce(max));
  final topLabel = topIdx < labels.length ? labels[topIdx] : 'unknown';

  return InferenceResult(topLabel, scores[topIdx], amplitude.toDouble());
}

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  Isolate? _mlIsolate;
  SendPort? _mlSendPort;
  ReceivePort? _mainReceivePort;
  bool _isRunning = false;

  final _plugin = FlutterAudioCapture();
  final List<double> _sampleBuffer = [];

  final StreamController<SoundEvent> _eventController =
  StreamController<SoundEvent>.broadcast();

  Stream<SoundEvent> get soundEvents => _eventController.stream;
  bool get isRunning => _isRunning;

  Future<void> start() async {
    if (_isRunning) return;

    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      debugPrint('Microphone permission denied');
      return;
    }

    Uint8List modelBytes;
    List<String> labels;
    try {
      final byteData = await rootBundle.load('assets/yamnet.tflite');
      modelBytes = byteData.buffer.asUint8List();

      final labelData =
      await rootBundle.loadString('assets/yamnet_class_map.csv');
      labels = labelData
          .split('\n')
          .skip(1)
          .where((line) => line.trim().isNotEmpty)
          .map((line) {
        final cols = line.split(',');
        return cols.length >= 3
            ? cols[2].trim().replaceAll('"', '')
            : cols[0].trim();
      })
          .toList();

      debugPrint(
          'Model loaded: ${modelBytes.length} bytes, ${labels.length} labels');
    } catch (e) {
      debugPrint('Failed to load model: $e');
      return;
    }

    _isRunning = true;

    _mainReceivePort = ReceivePort();
    _mlIsolate = await Isolate.spawn(
      mlIsolateEntry,
      IsolateInitData(_mainReceivePort!.sendPort, modelBytes, labels),
    );

    final completer = Completer<SendPort>();
    _mainReceivePort!.listen((message) {
      if (message is SendPort) {
        if (!completer.isCompleted) completer.complete(message);
      } else if (message is InferenceResult) {
        _handleResult(message);
      }
    });
    _mlSendPort = await completer.future;
    debugPrint('ML isolate ready');

    await _startRealCapture();
  }

  Future<void> _startRealCapture() async {
    _sampleBuffer.clear();

    await _plugin.init();

    await _plugin.start(
          (dynamic obj) {
        if (!_isRunning || _mlSendPort == null) return;

        final buffer = Float32List.fromList((obj as List).cast<double>());
        _sampleBuffer.addAll(buffer);

        while (_sampleBuffer.length >= 15600) {
          final window = List<double>.from(_sampleBuffer.sublist(0, 15600));
          _mlSendPort!.send(AudioChunk(window, 16000));
          _sampleBuffer.removeRange(0, 7800);
        }
      },
          (Object e) => debugPrint('Mic error: $e'),
      sampleRate: 16000,
      bufferSize: 2048,
    );

    debugPrint('Microphone capture started');
  }


  Future<void> stop() async {
    if (!_isRunning) return;
    _isRunning = false;

    await _plugin.stop();
    _sampleBuffer.clear();

    _mlIsolate?.kill(priority: Isolate.immediate);
    _mlIsolate = null;
    _mainReceivePort?.close();
    _mainReceivePort = null;
    _mlSendPort = null;
  }

  void dispose() {
    stop();
    _eventController.close();
  }

  void _handleResult(InferenceResult result) {
    if (!_isRunning) return;
    if (result.confidence < 0.40) return;

    debugPrint('YAMNet label: "${result.label}" confidence: ${result.confidence}');

    final profile = SoundRegistry.resolve(result.label);
    final event = SoundEvent(
      profile: profile,
      confidence: result.confidence,
      amplitude: result.amplitude,
      timestamp: DateTime.now(),
    );

    _eventController.add(event);
  }
}