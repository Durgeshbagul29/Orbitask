import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import '../services/livekit_service.dart';

/// Manages local & remote screen sharing state, toggle protection, and
/// system-initiated MediaProjection stop recovery.
class ScreenShareController extends ChangeNotifier {
  final LiveKitService _liveKit;

  ScreenShareController({required LiveKitService liveKit})
      : _liveKit = liveKit {
    _liveKit.onSystemScreenShareStopped = handleSystemScreenShareStopped;
  }

  bool _enabled = false;
  bool _isToggling = false;
  bool _disposed = false;
  VoidCallback? onSystemScreenShareStoppedNotice;

  bool get isEnabled => _enabled;
  bool get isToggling => _isToggling;

  void syncFromLocalParticipant(LocalParticipant? lp) {
    final next = lp?.isScreenShareEnabled() ?? false;
    if (_enabled != next) {
      _enabled = next;
      _safeNotify();
    }
  }

  ({Participant participant, TrackPublication publication})?
      findActiveScreenShare(List<Participant> participants) {
    for (final p in participants) {
      for (final pub in p.videoTrackPublications) {
        if (pub.source == TrackSource.screenShareVideo &&
            pub.track != null &&
            !pub.muted) {
          return (participant: p, publication: pub);
        }
      }
    }
    return null;
  }

  Future<bool> toggle({bool canToggle = true}) async {
    if (_isToggling || !canToggle) return _enabled;
    _isToggling = true;
    _safeNotify();

    final target = !_enabled;
    try {
      final result = await _liveKit.setScreenShareEnabled(target);
      _enabled = result;
      return result;
    } catch (e) {
      debugPrint('[ScreenShareController] toggle error: $e');
      _enabled =
          _liveKit.localParticipant?.isScreenShareEnabled() ?? false;
      if (!_enabled) {
        await _liveKit.stopScreenShareForegroundService();
      }
      rethrow;
    } finally {
      _isToggling = false;
      _safeNotify();
    }
  }

  void handleLocalTrackUnpublished() {
    _enabled = false;
    _liveKit.stopScreenShareForegroundService();
    _safeNotify();
  }

  Future<void> handleSystemScreenShareStopped() async {
    if (_disposed || _isToggling) return;
    final lpSharing =
        _liveKit.localParticipant?.isScreenShareEnabled() ?? false;
    if (!_enabled && !lpSharing) return;

    try {
      await _liveKit.setScreenShareEnabled(false);
    } catch (e) {
      debugPrint('[ScreenShareController] system stop cleanup error: $e');
      await _liveKit.stopScreenShareForegroundService();
    } finally {
      _enabled = false;
      _safeNotify();
      onSystemScreenShareStoppedNotice?.call();
    }
  }

  Future<void> reset() async {
    _enabled = false;
    _isToggling = false;
    await _liveKit.stopScreenShareForegroundService();
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    onSystemScreenShareStoppedNotice = null;
    super.dispose();
  }
}
