import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../controllers/global_call_controller.dart';
import '../../services/call_realtime_service.dart';
import 'widgets/incoming_call_actions.dart';
import 'widgets/incoming_call_avatar.dart';
import 'widgets/incoming_call_details.dart';
import 'widgets/incoming_call_header.dart';

/// Root-level host widget that renders the incoming-call overlay directly above
/// the active Navigator screen without resetting or duplicating navigation routes.
class IncomingCallOverlayHost extends StatelessWidget {
  final Widget child;
  final GlobalCallController? controller;

  const IncomingCallOverlayHost({
    super.key,
    required this.child,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final callController = controller ?? GlobalCallController.instance;

    return AnimatedBuilder(
      animation: callController,
      builder: (context, _) {
        final callEvent = callController.activeIncomingCall;
        final visible = callController.isOverlayVisible && callEvent != null;

        return Stack(
          children: [
            child,
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !visible,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (overlayChild, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(animation),
                        child: overlayChild,
                      ),
                    );
                  },
                  child: visible
                      ? IncomingCallScreen(
                          key: ValueKey('incoming_call_${callEvent.callId}'),
                          callEvent: callEvent,
                          callState: callController.state,
                          onAccept: callController.acceptIncomingCall,
                          onDecline: callController.declineIncomingCall,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Full-screen incoming meeting notification overlay.
/// Never turns on camera or microphone automatically.
class IncomingCallScreen extends StatelessWidget {
  final IncomingCallEvent callEvent;
  final GlobalCallState callState;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const IncomingCallScreen({
    super.key,
    required this.callEvent,
    this.callState = GlobalCallState.incoming,
    this.onAccept,
    this.onDecline,
  });

  String _statusLabel() {
    switch (callState) {
      case GlobalCallState.accepting:
        return 'Validating and joining meeting...';
      case GlobalCallState.connecting:
        return 'Connecting to LiveKit room...';
      case GlobalCallState.rejecting:
        return 'Declining call...';
      default:
        return 'Inviting you to join the meeting';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAccepting = callState == GlobalCallState.accepting ||
        callState == GlobalCallState.connecting;
    final isBusy = isAccepting || callState == GlobalCallState.rejecting;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0B1120),
                Color(0xFF0F172A),
                Color(0xFF111C33),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IncomingCallHeader(
                    projectName: callEvent.projectName,
                    callType: callEvent.callType,
                  ),
                  Column(
                    children: [
                      IncomingCallAvatar(
                        hostName: callEvent.hostName,
                        hostAvatarUrl: callEvent.hostAvatarUrl,
                        hostAvatarColor: callEvent.hostAvatarColor,
                      ),
                      const SizedBox(height: 24),
                      IncomingCallDetails(
                        title: callEvent.title,
                        hostName: callEvent.hostName,
                        statusText: _statusLabel(),
                      ),
                    ],
                  ),
                  IncomingCallActions(
                    isAccepting: isAccepting,
                    isBusy: isBusy,
                    onAccept: onAccept ??
                        GlobalCallController.instance.acceptIncomingCall,
                    onDecline: onDecline ??
                        () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            GlobalCallController.instance.declineIncomingCall();
                          }
                        },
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
