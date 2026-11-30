import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import 'screen_share_service.dart';

export 'screen_share_service.dart' show ScreenShareException;

/// Supported camera video quality presets.
enum CallVideoQuality {
  low('360p (Data Saver)', VideoParametersPresets.h360_169),
  balanced('540p (Balanced)', VideoParametersPresets.h540_169),
  high('720p (HD)', VideoParametersPresets.h720_169);

  final String label;
  final VideoParameters preset;
  const CallVideoQuality(this.label, this.preset);
}

/// Wraps LiveKit [Room] lifecycle, media publishing, device switching,
/// quality settings, screen sharing delegation, and data messages.
class LiveKitService {
  final ScreenShareService screenShareService;

  Room? _room;
  EventsListener<RoomEvent>? _listener;
  CallVideoQuality _videoQuality = CallVideoQuality.balanced;
  CameraPosition _cameraPosition = CameraPosition.front;
  String? _selectedVideoDeviceId;

  LiveKitService({
    ScreenShareService? screenShareService,
    VoidCallback? onSystemScreenShareStopped,
  }) : screenShareService = screenShareService ??
            ScreenShareService(
              onSystemScreenShareStopped: onSystemScreenShareStopped,
            );

  set onSystemScreenShareStopped(VoidCallback? callback) {
    screenShareService.onSystemScreenShareStopped = callback;
  }

  Room? get room => _room;
  LocalParticipant? get localParticipant => _room?.localParticipant;
  bool get isConnected =>
      _room?.connectionState == ConnectionState.connected;
  CallVideoQuality get videoQuality => _videoQuality;
  String? get selectedVideoDeviceId =>
      _selectedVideoDeviceId ?? _room?.selectedVideoInputDeviceId;

  /// Creates and connects a LiveKit [Room] using backend-issued credentials.
  Future<Room> connect({
    required String url,
    required String token,
    required bool enableMicrophone,
    required bool enableCamera,
    CameraPosition cameraPosition = CameraPosition.front,
    CallVideoQuality videoQuality = CallVideoQuality.balanced,
    void Function(RoomEvent event)? onRoomEvent,
  }) async {
    await disconnect();
    _cameraPosition = cameraPosition;
    _videoQuality = videoQuality;

    final room = Room(
      roomOptions: RoomOptions(
        adaptiveStream: true,
        dynacast: true,
        defaultCameraCaptureOptions: CameraCaptureOptions(
          cameraPosition: cameraPosition,
          params: videoQuality.preset,
        ),
        defaultAudioCaptureOptions: const AudioCaptureOptions(
          echoCancellation: true,
          noiseSuppression: true,
          autoGainControl: true,
        ),
        defaultVideoPublishOptions: const VideoPublishOptions(
          simulcast: true,
          videoEncoding: VideoEncoding(
            maxBitrate: 900 * 1000,
            maxFramerate: 24,
          ),
        ),
        defaultAudioPublishOptions: const AudioPublishOptions(
          dtx: true,
        ),
      ),
    );

    _room = room;
    _listener = room.createListener();
    if (onRoomEvent != null) {
      _listener!.listen(onRoomEvent);
    }

    await room.connect(
      url.trim(),
      token.trim(),
      connectOptions: const ConnectOptions(
        autoSubscribe: true,
      ),
    );

    screenShareService.bindParticipant(room.localParticipant);

    // Explicitly apply user's chosen lobby mic/camera states
    if (enableMicrophone) {
      try {
        await room.localParticipant?.setMicrophoneEnabled(
          true,
          audioCaptureOptions: room.roomOptions.defaultAudioCaptureOptions,
        );
      } catch (e) {
        debugPrint('[LiveKitService] Failed to enable mic on join: $e');
      }
    }

    if (enableCamera) {
      try {
        await room.localParticipant?.setCameraEnabled(
          true,
          cameraCaptureOptions: CameraCaptureOptions(
            cameraPosition: _cameraPosition,
            deviceId: _selectedVideoDeviceId,
            params: _videoQuality.preset,
          ),
        );
      } catch (e) {
        debugPrint('[LiveKitService] Failed to enable camera on join: $e');
      }
    }

    return room;
  }

  Future<void> setMicrophoneEnabled(bool enabled) async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    await lp.setMicrophoneEnabled(enabled);
  }

  Future<void> setCameraEnabled(bool enabled) async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    await lp.setCameraEnabled(
      enabled,
      cameraCaptureOptions: CameraCaptureOptions(
        cameraPosition: _cameraPosition,
        deviceId: _selectedVideoDeviceId,
        params: _videoQuality.preset,
      ),
    );
  }

  LocalVideoTrack? get _localCameraTrack {
    final lp = _room?.localParticipant;
    if (lp == null) return null;
    final videoPub = lp.videoTrackPublications
        .where((p) => p.source == TrackSource.camera)
        .firstOrNull;
    final track = videoPub?.track;
    return track is LocalVideoTrack ? track : null;
  }

  Future<void> switchCamera(CameraPosition newPosition) async {
    _cameraPosition = newPosition;
    _selectedVideoDeviceId = null;
    final track = _localCameraTrack;
    if (track != null) {
      await track.setCameraPosition(newPosition);
    }
  }

  /// Switches to a specific camera [MediaDevice] on the active camera track.
  Future<void> selectVideoInput(MediaDevice device) async {
    _selectedVideoDeviceId = device.deviceId;
    Hardware.instance.selectedVideoInput = device;
    final track = _localCameraTrack;
    if (track != null) {
      await track.switchCamera(device.deviceId);
    }
  }

  /// Switches microphone input device on the active LiveKit room.
  Future<void> selectAudioInput(MediaDevice device) async {
    final r = _room;
    if (r == null) {
      await Hardware.instance.selectAudioInput(device);
      return;
    }
    await r.setAudioInputDevice(device);
  }

  /// Updates the camera capture resolution/bitrate quality preset.
  Future<void> setVideoQuality(CallVideoQuality quality) async {
    _videoQuality = quality;
    final track = _localCameraTrack;
    if (track != null) {
      await track.restartTrack(
        CameraCaptureOptions(
          cameraPosition: _cameraPosition,
          deviceId: _selectedVideoDeviceId,
          params: quality.preset,
        ),
      );
    }
  }

  /// Checks whether screen sharing is supported on the current device/platform.
  Future<bool> isScreenShareSupported() => screenShareService.isSupported();

  /// Starts or stops Android MediaProjection / screen sharing cleanly.
  Future<bool> setScreenShareEnabled(bool enabled) async {
    final lp = _room?.localParticipant;
    if (lp == null || !isConnected) {
      throw const ScreenShareException(
        'Cannot share screen before connecting to the meeting.',
        code: 'not_connected',
      );
    }

    if (enabled) {
      return await screenShareService.startScreenShare(lp);
    } else {
      await screenShareService.stopScreenShare(lp);
      return false;
    }
  }

  /// Stops the Android screen-sharing foreground service and display monitor.
  Future<void> stopScreenShareForegroundService() =>
      screenShareService.stopForegroundService();

  /// Publishes a JSON data payload (used for emoji reactions & hand-raise sync).
  Future<void> publishData(Map<String, dynamic> payload) async {
    final lp = _room?.localParticipant;
    if (lp == null) return;
    final bytes = utf8.encode(jsonEncode(payload));
    await lp.publishData(bytes, reliable: true);
  }

  /// Disconnects from the LiveKit room and releases all media/foreground resources.
  Future<void> disconnect() async {
    final lp = _room?.localParticipant;
    if (lp != null) {
      try {
        await screenShareService.stopScreenShare(lp);
      } catch (_) {}
      try {
        if (lp.isMicrophoneEnabled()) {
          await lp.setMicrophoneEnabled(false);
        }
      } catch (_) {}
      try {
        if (lp.isCameraEnabled()) {
          await lp.setCameraEnabled(false);
        }
      } catch (_) {}
    } else {
      await screenShareService.stopForegroundService();
    }

    screenShareService.bindParticipant(null);

    try {
      await _listener?.dispose();
    } catch (_) {}
    _listener = null;

    try {
      await _room?.disconnect();
    } catch (_) {}
    try {
      await _room?.dispose();
    } catch (_) {}
    _room = null;
  }

  /// Disposes channel callbacks when the owning controller is disposed.
  void dispose() {
    screenShareService.dispose();
  }
}
