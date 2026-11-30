import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show Helper;
import 'package:livekit_client/livekit_client.dart';

/// Supported audio output routes.
enum CallAudioRoute {
  speaker,
  earpiece,
  bluetooth,
  wiredHeadset,
}

/// Manages real WebRTC/LiveKit audio routing (speakerphone, earpiece, wired, Bluetooth),
/// microphone input selection, and OS audio-focus / phone-call interruptions.
class CallAudioService extends ChangeNotifier {
  CallAudioService._() {
    if (!kIsWeb && Platform.isAndroid) {
      _audioFocusChannel.setMethodCallHandler(_handleAudioFocusCall);
    }
  }

  static final CallAudioService instance = CallAudioService._();

  static const MethodChannel _audioFocusChannel =
      MethodChannel('com.abracadabra.projectchat/audio_focus');

  StreamSubscription<List<MediaDevice>>? _deviceSub;
  List<MediaDevice> _audioOutputs = [];
  List<MediaDevice> _audioInputs = [];
  List<MediaDevice> _videoInputs = [];
  MediaDevice? _selectedOutput;
  MediaDevice? _selectedInput;
  bool _speakerOn = true;
  bool _initialized = false;
  bool _audioInterrupted = false;

  void Function(bool interrupted)? onAudioInterruptionChanged;

  List<MediaDevice> get audioOutputs => List.unmodifiable(_audioOutputs);
  List<MediaDevice> get audioInputs => List.unmodifiable(_audioInputs);
  List<MediaDevice> get videoInputs => List.unmodifiable(_videoInputs);
  MediaDevice? get selectedOutput => _selectedOutput;
  MediaDevice? get selectedInput => _selectedInput;
  bool get isSpeakerOn => _speakerOn;
  bool get isAudioInterrupted => _audioInterrupted;

  CallAudioRoute get currentRoute {
    final label = (_selectedOutput?.label ?? '').toLowerCase();
    if (label.contains('bluetooth') || label.contains('bt')) {
      return CallAudioRoute.bluetooth;
    }
    if (label.contains('wired') ||
        label.contains('headset') ||
        label.contains('usb')) {
      return CallAudioRoute.wiredHeadset;
    }
    return _speakerOn ? CallAudioRoute.speaker : CallAudioRoute.earpiece;
  }

  Future<dynamic> _handleAudioFocusCall(MethodCall call) async {
    if (call.method == 'onAudioFocusChanged') {
      final state = call.arguments?.toString() ?? '';
      if (state == 'loss' || state == 'loss_transient') {
        if (!_audioInterrupted) {
          _audioInterrupted = true;
          onAudioInterruptionChanged?.call(true);
          notifyListeners();
        }
      } else if (state == 'gain') {
        if (_audioInterrupted) {
          _audioInterrupted = false;
          await setSpeakerphone(_speakerOn);
          onAudioInterruptionChanged?.call(false);
          notifyListeners();
        }
      }
    }
    return null;
  }

  /// Initializes audio device monitoring, requests communication audio focus,
  /// and configures the initial audio route.
  Future<void> initialize({bool defaultSpeaker = true}) async {
    _speakerOn = defaultSpeaker;
    _audioInterrupted = false;

    if (!_initialized) {
      _initialized = true;
      _deviceSub = Hardware.instance.onDeviceChange.stream.listen((devices) {
        _updateDevicesFromList(devices);
        notifyListeners();
      });
    }

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _audioFocusChannel.invokeMethod<bool>('requestAudioFocus');
      } on MissingPluginException {
        // Ignore in unit tests.
      } catch (e) {
        debugPrint('[CallAudioService] requestAudioFocus failed: $e');
      }
    }

    await refreshDevices();
    await setSpeakerphone(defaultSpeaker);
  }

  void _updateDevicesFromList(List<MediaDevice> devices) {
    _audioOutputs = devices.where((d) => d.kind == 'audiooutput').toList();
    _audioInputs = devices.where((d) => d.kind == 'audioinput').toList();
    _videoInputs = devices.where((d) => d.kind == 'videoinput').toList();
    _syncSelectedDevices();
  }

  Future<void> refreshDevices() async {
    try {
      final devices = await Hardware.instance.enumerateDevices();
      _updateDevicesFromList(devices);
      notifyListeners();
    } catch (e) {
      debugPrint('[CallAudioService] enumerateDevices failed: $e');
    }
  }

  void _syncSelectedDevices() {
    if (_audioOutputs.isEmpty) {
      _selectedOutput = null;
    } else if (_selectedOutput != null) {
      final match = _audioOutputs
          .where((d) => d.deviceId == _selectedOutput!.deviceId)
          .firstOrNull;
      _selectedOutput = match ?? _audioOutputs.first;
    } else {
      _selectedOutput = _audioOutputs.first;
    }

    if (_audioInputs.isEmpty) {
      _selectedInput = null;
    } else if (_selectedInput != null) {
      final match = _audioInputs
          .where((d) => d.deviceId == _selectedInput!.deviceId)
          .firstOrNull;
      _selectedInput = match ?? _audioInputs.first;
    } else {
      _selectedInput = _audioInputs.first;
    }
  }

  /// Toggles loudspeaker vs earpiece.
  Future<void> setSpeakerphone(bool enabled) async {
    _speakerOn = enabled;
    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        await Hardware.instance.setSpeakerphoneOn(enabled);
      }
    } catch (e) {
      debugPrint('[CallAudioService] setSpeakerphoneOn($enabled) failed: $e');
    }
    notifyListeners();
  }

  /// Selects a specific audio output device (Bluetooth, wired headset, speaker, earpiece).
  Future<void> selectAudioOutput(MediaDevice device) async {
    _selectedOutput = device;
    final label = device.label.toLowerCase();
    try {
      await Hardware.instance.selectAudioOutput(device);
      if (label.contains('speaker')) {
        _speakerOn = true;
        await Hardware.instance.setSpeakerphoneOn(true);
      } else if (label.contains('earpiece')) {
        _speakerOn = false;
        await Hardware.instance.setSpeakerphoneOn(false);
      }
    } catch (e) {
      debugPrint('[CallAudioService] selectAudioOutput failed: $e');
    }
    notifyListeners();
  }

  /// Selects a specific microphone / audio input device.
  Future<void> selectAudioInput(MediaDevice device) async {
    _selectedInput = device;
    try {
      await Hardware.instance.selectAudioInput(device);
    } catch (e) {
      debugPrint('[CallAudioService] selectAudioInput failed: $e');
    }
    notifyListeners();
  }

  /// Cleanly releases audio device listener, audio focus, and Android communication device.
  Future<void> disposeAudio() async {
    await _deviceSub?.cancel();
    _deviceSub = null;
    _initialized = false;
    _audioInterrupted = false;
    onAudioInterruptionChanged = null;
    _audioOutputs = [];
    _audioInputs = [];
    _videoInputs = [];
    _selectedOutput = null;
    _selectedInput = null;

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await _audioFocusChannel.invokeMethod<bool>('abandonAudioFocus');
      } on MissingPluginException {
      } catch (_) {}
      try {
        await Helper.clearAndroidCommunicationDevice();
      } catch (_) {}
    }
  }
}
