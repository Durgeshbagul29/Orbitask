import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/storage/session_manager.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../models/meeting_model.dart';
import '../../models/video_call_model.dart';
import '../../services/call_audio_service.dart';
import '../../services/call_permission_service.dart';
import '../../services/video_call_api_service.dart';
import '../video_call/video_call_screen.dart';
import 'widgets/camera_preview.dart';
import 'widgets/join_meeting_button.dart';
import 'widgets/lobby_device_controls.dart';

enum MeetingLobbyMode { preJoin, postCall }

/// Google Meet-style pre-join & post-call lobby screen.
/// Pre-join allows testing camera, mic, camera switching, and audio routing before joining.
/// Post-call displays meeting-ended status, meeting summary, Rejoin (when permitted), and Back to Workspace.
class MeetingLobbyScreen extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final MeetingModel meeting;
  final VideoCallSessionModel? preloadedSession;
  final MeetingLobbyMode mode;
  final bool endedByHost;
  final bool endedRemotely;
  final Duration? callDuration;
  final bool allowRejoin;
  final VideoCallApiService? api;

  const MeetingLobbyScreen({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.meeting,
    this.preloadedSession,
    this.mode = MeetingLobbyMode.preJoin,
    this.endedByHost = false,
    this.endedRemotely = false,
    this.callDuration,
    this.allowRejoin = false,
    this.api,
  });

  const MeetingLobbyScreen.postCall({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.meeting,
    this.endedByHost = false,
    this.endedRemotely = false,
    this.callDuration,
    bool? allowRejoin,
    this.api,
  })  : preloadedSession = null,
        mode = MeetingLobbyMode.postCall,
        allowRejoin = allowRejoin ?? (!endedByHost && !endedRemotely);

  @override
  State<MeetingLobbyScreen> createState() => _MeetingLobbyScreenState();
}

class _MeetingLobbyScreenState extends State<MeetingLobbyScreen> {
  bool _micEnabled = false;
  bool _cameraEnabled = false;
  bool _micPermissionGranted = false;
  bool _cameraPermissionGranted = false;
  bool _isJoining = false;
  bool _isRejoining = false;
  late bool _canRejoin;
  bool _navigatedToCall = false;
  CameraPosition _cameraPosition = CameraPosition.front;
  LocalVideoTrack? _previewTrack;

  VideoCallApiService get _api => widget.api ?? const VideoCallApiService();

  @override
  void initState() {
    super.initState();
    _canRejoin = widget.allowRejoin &&
        !widget.endedByHost &&
        !widget.endedRemotely &&
        !widget.meeting.isEnded;
    if (widget.mode == MeetingLobbyMode.preJoin) {
      _initLobby();
    }
  }

  Future<void> _initLobby() async {
    final status = await CallPermissionService.instance.checkPermissions();
    if (!mounted) return;
    setState(() {
      _micPermissionGranted = status.microphoneGranted;
      _cameraPermissionGranted = status.cameraGranted;
    });
    await CallAudioService.instance.initialize(defaultSpeaker: true);
  }

  Future<void> _toggleMic() async {
    if (!_micPermissionGranted) {
      final result =
          await CallPermissionService.instance.requestMeetingPermissions(
        context: context,
        requestMicrophone: true,
        requestCamera: false,
      );
      if (!mounted) return;
      setState(() => _micPermissionGranted = result.microphoneGranted);
      if (!result.microphoneGranted) {
        AppToast.warning('Microphone permission is required to speak.');
        return;
      }
    }
    setState(() => _micEnabled = !_micEnabled);
  }

  Future<void> _toggleCamera() async {
    if (!_cameraPermissionGranted) {
      final result =
          await CallPermissionService.instance.requestMeetingPermissions(
        context: context,
        requestMicrophone: false,
        requestCamera: true,
      );
      if (!mounted) return;
      setState(() => _cameraPermissionGranted = result.cameraGranted);
      if (!result.cameraGranted) {
        AppToast.info(
            'Camera permission denied. You can still join with audio only.');
        return;
      }
    }

    if (_cameraEnabled) {
      await _disposePreviewTrack();
      if (mounted) setState(() => _cameraEnabled = false);
    } else {
      await _startPreviewTrack();
    }
  }

  Future<void> _startPreviewTrack() async {
    try {
      await _disposePreviewTrack();
      final track = await LocalVideoTrack.createCameraTrack(
        CameraCaptureOptions(
          cameraPosition: _cameraPosition,
          params: VideoParametersPresets.h540_169,
        ),
      );
      if (!mounted) {
        await track.stop();
        await track.dispose();
        return;
      }
      setState(() {
        _previewTrack = track;
        _cameraEnabled = true;
      });
    } catch (e) {
      AppToast.error('Camera unavailable on this device.');
      if (mounted) setState(() => _cameraEnabled = false);
    }
  }

  Future<void> _switchCamera() async {
    final next = _cameraPosition == CameraPosition.front
        ? CameraPosition.back
        : CameraPosition.front;
    setState(() => _cameraPosition = next);
    final track = _previewTrack;
    if (track != null && _cameraEnabled) {
      try {
        await track.setCameraPosition(next);
      } catch (_) {
        await _startPreviewTrack();
      }
    }
  }

  Future<void> _disposePreviewTrack() async {
    final track = _previewTrack;
    _previewTrack = null;
    if (track != null) {
      try {
        await track.stop();
      } catch (_) {}
      try {
        await track.dispose();
      } catch (_) {}
    }
  }

  Future<void> _joinMeeting() async {
    if (_isJoining) return;

    // Request mic permission if user wants mic enabled (or explain if denied)
    if (_micEnabled && !_micPermissionGranted) {
      final result =
          await CallPermissionService.instance.requestMeetingPermissions(
        context: context,
        requestMicrophone: true,
        requestCamera: false,
      );
      if (!mounted) return;
      _micPermissionGranted = result.microphoneGranted;
      if (!result.microphoneGranted) {
        _micEnabled = false;
      }
    }

    setState(() => _isJoining = true);
    _navigatedToCall = true;
    await _disposePreviewTrack();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VideoCallScreen(
          projectId: widget.projectId,
          callId: widget.meeting.id,
          projectName: widget.projectName,
          meeting: widget.meeting,
          preloadedSession: widget.preloadedSession,
          initialMicEnabled: _micEnabled,
          initialCameraEnabled: _cameraEnabled,
          initialCameraPosition: _cameraPosition,
        ),
      ),
    );
  }

  Future<void> _rejoinMeeting() async {
    if (_isRejoining || !_canRejoin) return;
    setState(() => _isRejoining = true);

    try {
      final session = await _api.joinCall(
        projectId: widget.projectId,
        callId: widget.meeting.id,
      );
      if (!mounted) return;
      if (session.call.isEnded || !session.hasValidCredentials) {
        setState(() {
          _canRejoin = false;
          _isRejoining = false;
        });
        AppToast.info('This meeting has already ended.');
        return;
      }

      _navigatedToCall = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            projectId: widget.projectId,
            callId: widget.meeting.id,
            projectName: widget.projectName,
            meeting: session.call,
            preloadedSession: session,
            initialMicEnabled: _micEnabled,
            initialCameraEnabled: _cameraEnabled,
            initialCameraPosition: _cameraPosition,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().toLowerCase();
      if (msg.contains('ended') || msg.contains('410') || msg.contains('404')) {
        setState(() => _canRejoin = false);
        AppToast.info('This meeting has already ended.');
      } else {
        AppToast.error('Unable to rejoin meeting. Please try again.');
      }
      setState(() => _isRejoining = false);
    }
  }

  void _backToWorkspace() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '${hours}h ${mins}m ${secs}s';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${secs}s';
    return '${d.inSeconds}s';
  }

  @override
  void dispose() {
    _disposePreviewTrack();
    if (widget.mode == MeetingLobbyMode.preJoin && !_navigatedToCall) {
      CallAudioService.instance.disposeAudio();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode == MeetingLobbyMode.postCall) {
      return _buildPostCallScaffold(context);
    }
    final c = context.colors;
    final user = SessionManager.instance.currentUser;

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: c.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Meeting Lobby',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Meeting info header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.projectName,
                            style: TextStyle(
                              color: c.accentStrong,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.people_outline_rounded,
                            size: 16, color: c.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.meeting.participantCount} in call',
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.meeting.title,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Host: ${widget.meeting.hostName}',
                      style: TextStyle(
                        color: c.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Camera Preview
              LobbyCameraPreview(
                videoTrack: _previewTrack,
                cameraEnabled: _cameraEnabled,
                cameraPermissionGranted: _cameraPermissionGranted,
                userName: user?.name ?? 'You',
                avatarUrl: user?.avatarUrl,
                avatarColor: user?.avatarColor,
                onRequestPermission: _toggleCamera,
              ),
              const SizedBox(height: 22),

              // Device Controls
              LobbyDeviceControls(
                micEnabled: _micEnabled,
                cameraEnabled: _cameraEnabled,
                micPermissionGranted: _micPermissionGranted,
                cameraPermissionGranted: _cameraPermissionGranted,
                audioService: CallAudioService.instance,
                onToggleMic: _toggleMic,
                onToggleCamera: _toggleCamera,
                onSwitchCamera: _switchCamera,
              ),
              const SizedBox(height: 26),

              // Join CTA
              JoinMeetingButton(
                isLoading: _isJoining,
                onPressed: _joinMeeting,
              ),
              const SizedBox(height: 10),
                Center(
                child: Text(
                  _micEnabled || _cameraEnabled
                      ? 'Joining with ${_micEnabled ? 'mic on' : 'mic muted'} and ${_cameraEnabled ? 'camera on' : 'camera off'}'
                      : 'Joining muted with camera off',
                  style: TextStyle(
                    color: c.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostCallScaffold(BuildContext context) {
    final c = context.colors;
    final isEnded = widget.endedByHost || widget.endedRemotely || !_canRejoin;
    final headline = widget.endedByHost
        ? 'Meeting Ended'
        : widget.endedRemotely
            ? 'Meeting Ended by Host'
            : _canRejoin
                ? 'You Left the Meeting'
                : 'Meeting Ended';
    final subtitle = widget.endedByHost
        ? 'The meeting has been ended for all participants.'
        : widget.endedRemotely
            ? 'The host ended the meeting for everyone.'
            : _canRejoin
                ? 'The meeting is still active. You can rejoin or return to your workspace.'
                : 'This meeting is no longer active.';

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        backgroundColor: c.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: c.textPrimary, size: 20),
          onPressed: _backToWorkspace,
        ),
        title: Text(
          'Meeting Lobby',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: isEnded
                          ? c.accentSoft
                          : const Color(0xFF10B981).withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isEnded
                          ? Icons.call_end_rounded
                          : Icons.waving_hand_rounded,
                      size: 38,
                      color: isEnded
                          ? c.accentStrong
                          : const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: c.textMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Meeting summary card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(18),
                      border:
                          Border.all(color: c.border.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.accentSoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.projectName,
                                style: TextStyle(
                                  color: c.accentStrong,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isEnded
                                    ? c.danger.withValues(alpha: 0.12)
                                    : const Color(0xFF10B981)
                                        .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isEnded ? 'Ended' : 'Active',
                                style: TextStyle(
                                  color: isEnded
                                      ? c.danger
                                      : const Color(0xFF10B981),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.meeting.title,
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Host: ${widget.meeting.hostName}',
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        if (widget.callDuration != null &&
                            widget.callDuration!.inSeconds > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Duration: ${_formatDuration(widget.callDuration!)}',
                            style: TextStyle(
                              color: c.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_canRejoin) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isRejoining ? null : _rejoinMeeting,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: _isRejoining
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.video_call_rounded),
                        label: Text(
                          _isRejoining ? 'Rejoining...' : 'Rejoin Meeting',
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: _canRejoin
                        ? OutlinedButton.icon(
                            onPressed: _backToWorkspace,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: c.textPrimary,
                              side: BorderSide(color: c.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 19),
                            label: const Text(
                              'Back to Workspace',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: _backToWorkspace,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 19),
                            label: const Text(
                              'Back to Workspace',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
