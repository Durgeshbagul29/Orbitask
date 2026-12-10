import 'dart:async';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../controllers/call_connection_controller.dart';
import '../../controllers/global_call_controller.dart';
import '../../controllers/video_call_controller.dart';
import '../../models/meeting_model.dart';
import '../../models/video_call_model.dart';
import '../../services/call_audio_service.dart';
import '../../services/livekit_service.dart';
import '../meeting_lobby/meeting_lobby_screen.dart';
import '../meeting_lobby/widgets/audio_device_selector.dart';
import 'widgets/meeting_chat_panel.dart';
import 'widgets/meeting_control_bar.dart';
import 'widgets/meeting_more_options.dart';
import 'widgets/meeting_participants_panel.dart';
import 'widgets/meeting_reaction_panel.dart';
import 'widgets/meeting_settings_panel.dart';
import 'widgets/meeting_top_bar.dart';
import 'widgets/screen_share_view.dart';
import 'widgets/video_grid.dart';

/// Main Google Meet-style active video call screen powered by LiveKit.
class VideoCallScreen extends StatefulWidget {
  final dynamic projectId;
  final int callId;
  final String projectName;
  final MeetingModel? meeting;
  final VideoCallSessionModel? preloadedSession;
  final bool initialMicEnabled;
  final bool initialCameraEnabled;
  final CameraPosition initialCameraPosition;
  final VideoCallController? existingController;

  const VideoCallScreen({
    super.key,
    required this.projectId,
    required this.callId,
    required this.projectName,
    this.meeting,
    this.preloadedSession,
    this.initialMicEnabled = false,
    this.initialCameraEnabled = false,
    this.initialCameraPosition = CameraPosition.front,
    this.existingController,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen>
    with WidgetsBindingObserver {
  late final VideoCallController _controller;
  bool _wasCameraOnBeforeBackground = false;
  bool _handledRemoteEnd = false;
  bool _navigatedToLobby = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _controller = widget.existingController ??
        VideoCallController(
          projectId: widget.projectId,
          callId: widget.callId,
          projectName: widget.projectName,
          initialMeeting: widget.meeting,
          preloadedSession: widget.preloadedSession,
        );
    _controller.onSystemScreenShareStoppedNotice = () {
      if (mounted) {
        AppToast.info('Screen sharing was stopped.');
      }
    };
    _controller.addListener(_onControllerUpdate);
    _controller.connectionController.addListener(_onControllerUpdate);

    if (widget.existingController == null) {
      _controller.joinAndConnect(
        enableMicrophone: widget.initialMicEnabled,
        enableCamera: widget.initialCameraEnabled,
        cameraPosition: widget.initialCameraPosition,
      );
    } else if (_controller.callEndedRemotely) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onControllerUpdate();
      });
    }
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    if (_controller.callEndedRemotely &&
        _controller.remoteCleanupComplete &&
        !_handledRemoteEnd) {
      _handledRemoteEnd = true;
      AppToast.info('The host ended the meeting.');
      _navigateToLobby(endedByHost: false, endedRemotely: true);
      return;
    }
    setState(() {});
  }

  void _navigateToLobby({
    required bool endedByHost,
    required bool endedRemotely,
  }) {
    if (!mounted || _navigatedToLobby) return;
    _navigatedToLobby = true;

    final meetingSnapshot = _controller.meeting ??
        widget.meeting ??
        MeetingModel(
          id: widget.callId,
          projectId: int.tryParse(widget.projectId.toString()) ?? 0,
          projectName: widget.projectName,
          title: widget.projectName,
          status: (endedByHost || endedRemotely)
              ? MeetingStatus.ended
              : MeetingStatus.active,
        );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => MeetingLobbyScreen.postCall(
          projectId: widget.projectId,
          projectName: widget.projectName,
          meeting: meetingSnapshot,
          endedByHost: endedByHost,
          endedRemotely: endedRemotely,
          callDuration: _controller.elapsed,
          allowRejoin: !endedByHost && !endedRemotely && !meetingSnapshot.isEnded,
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Pause camera when backgrounded (OS policy); keep audio active
      if (_controller.cameraEnabled && !_controller.screenShareEnabled) {
        _wasCameraOnBeforeBackground = true;
        _controller.toggleCamera();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_wasCameraOnBeforeBackground && !_controller.cameraEnabled) {
        _wasCameraOnBeforeBackground = false;
        _controller.toggleCamera();
      }
    } else if (state == AppLifecycleState.detached) {
      unawaited(_controller.leaveMeeting());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.connectionController.removeListener(_onControllerUpdate);
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    GlobalCallController.instance.onVideoCallScreenClosed(widget.callId);
    super.dispose();
  }

  Future<void> _leave() async {
    if (_controller.isLeaving || _navigatedToLobby) return;
    await _controller.leaveMeeting();
    _navigateToLobby(endedByHost: false, endedRemotely: false);
  }

  Future<void> _confirmEndForEveryone() async {
    final c = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'End Meeting for Everyone?',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          'This will disconnect all participants and close the meeting.',
          style: TextStyle(color: c.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: c.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End for All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _controller.endMeetingForEveryone();
        _navigateToLobby(endedByHost: true, endedRemotely: false);
      } catch (e) {
        AppToast.error(e.toString());
      }
    }
  }

  Future<void> _toggleScreenShare() async {
    if (_controller.isTogglingScreenShare) return;
    try {
      await _controller.toggleScreenShare();
    } on ScreenShareException catch (e) {
      if (e.isCancelled) {
        AppToast.info('Screen sharing cancelled.');
      } else if (e.isUnsupported) {
        AppToast.info(e.message);
      } else {
        AppToast.error(e.message);
      }
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('denied')) {
        AppToast.info('Screen sharing permission cancelled.');
      } else {
        AppToast.error('Unable to start screen sharing.');
      }
    }
  }

  void _openSettings() {
    MeetingSettingsPanel.show(
      context,
      controller: _controller,
      onToggleScreenShare: _toggleScreenShare,
    );
  }

  void _openAudioSelector() {
    final c = context.colors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Audio Output',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              AudioDeviceSelector(audioService: CallAudioService.instance),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conn = _controller.connectionController;
    final screenShare = _controller.activeScreenShare;
    final isFullScreen = _controller.fullScreenParticipant != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          if (isFullScreen) {
            _controller.exitFullScreen();
            return;
          }
          await _leave();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1120),
        body: SafeArea(
          child: Stack(
            children: [
              // Main video stage or screen share presentation
              Column(
                children: [
                  if (!isFullScreen)
                    MeetingTopBar(
                      title: _controller.meeting?.title ?? widget.projectName,
                      statusLabel: _controller.meeting?.status.label ?? 'Live',
                      elapsed: _controller.elapsed,
                      participantCount: _controller.participantCount,
                      connectionStatus: conn.status,
                      onAudioRouteTap: _openAudioSelector,
                      onSettingsTap: _openSettings,
                    ),
                  Expanded(
                    child: _controller.isJoining
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 14),
                                Text(
                                  'Connecting to meeting...',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : conn.isFailed || _controller.fatalError != null
                            ? _buildErrorOverlay(
                                _controller.fatalError ??
                                    conn.errorMessage ??
                                    'Connection failed.',
                              )
                            : screenShare != null
                                ? Column(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: ScreenShareView(
                                          presenter: screenShare.participant,
                                          publication: screenShare.publication,
                                          isLocalPresenter:
                                              screenShare.participant
                                                  is LocalParticipant,
                                          onStopSharing: _toggleScreenShare,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: VideoGrid(
                                            controller: _controller),
                                      ),
                                    ],
                                  )
                                : VideoGrid(controller: _controller),
                  ),
                  MeetingControlBar(
                    micEnabled: _controller.micEnabled,
                    cameraEnabled: _controller.cameraEnabled,
                    screenShareEnabled: _controller.screenShareEnabled,
                    handRaised: _controller.handRaised,
                    participantCount: _controller.participantCount,
                    canEndForEveryone: _controller.canEndForEveryone,
                    isLeaving: _controller.isLeaving,
                    onToggleMic: () async {
                      try {
                        await _controller.toggleMicrophone();
                      } catch (_) {
                        AppToast.error('Microphone unavailable.');
                      }
                    },
                    onToggleCamera: () async {
                      try {
                        await _controller.toggleCamera();
                      } catch (_) {
                        AppToast.error('Camera unavailable.');
                      }
                    },
                    onSwitchCamera: _controller.switchCamera,
                    onToggleScreenShare: _toggleScreenShare,
                    onToggleHandRaise: _controller.toggleHandRaise,
                    onOpenReactions: () =>
                        MeetingReactionPanel.showPicker(context, _controller),
                    onOpenParticipants: () =>
                        MeetingParticipantsPanel.show(context, _controller),
                    onOpenChat: () =>
                        MeetingChatPanel.show(context, _controller),
                    onOpenMore: () => MeetingMoreOptions.show(
                      context,
                      controller: _controller,
                      onAudioOutput: _openAudioSelector,
                      onToggleScreenShare: _toggleScreenShare,
                      onSwitchCamera: _controller.switchCamera,
                      onOpenSettings: _openSettings,
                      onEndForEveryone: _confirmEndForEveryone,
                    ),
                    onLeave: _leave,
                    onEndForEveryone: _controller.canEndForEveryone
                        ? _confirmEndForEveryone
                        : null,
                  ),
                ],
              ),

              // Floating emoji reactions overlay
              MeetingReactionPanel(reactions: _controller.floatingReactions),

              // Reconnecting banner
              if (conn.status == CallConnectionStatus.reconnecting)
                Positioned(
                  top: 66,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      conn.errorMessage ?? 'Reconnecting...',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              // Leaving / Ending overlay
              if (_controller.isLeaving)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.65),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 14),
                          Text(
                            _controller.endedByHost ||
                                    _controller.callEndedRemotely
                                ? 'Ending meeting...'
                                : 'Leaving meeting...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(String message) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: Color(0xFFEF4444), size: 52),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: _leave,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                  ),
                  child: const Text('Leave'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _controller.retryConnection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
