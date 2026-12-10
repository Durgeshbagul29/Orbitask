import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projectchat/features/video_call/controllers/participant_controller.dart';
import 'package:projectchat/features/video_call/controllers/video_call_controller.dart';
import 'package:projectchat/features/video_call/models/meeting_model.dart';
import 'package:projectchat/features/video_call/models/video_call_model.dart';
import 'package:projectchat/features/video_call/screens/meeting_lobby/meeting_lobby_screen.dart';
import 'package:projectchat/features/video_call/services/video_call_api_service.dart';

class _FakeVideoCallApi extends VideoCallApiService {
  int endCalls = 0;
  int leaveCalls = 0;
  int joinCalls = 0;
  bool shouldFailEnd = false;
  bool returnEndedOnJoin = false;

  @override
  Future<void> endCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    endCalls++;
    if (shouldFailEnd) {
      throw Exception('Network error ending call');
    }
  }

  @override
  Future<void> leaveCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    leaveCalls++;
  }

  @override
  Future<VideoCallSessionModel> joinCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    joinCalls++;
    return VideoCallSessionModel(
      call: MeetingModel(
        id: int.tryParse(callId.toString()) ?? 40,
        projectId: int.tryParse(projectId.toString()) ?? 7,
        title: 'Sprint Sync',
        status: returnEndedOnJoin ? MeetingStatus.ended : MeetingStatus.active,
      ),
      token: returnEndedOnJoin ? '' : 'header.payload.signature',
      livekitUrl: returnEndedOnJoin ? '' : 'wss://livekit.example.com',
    );
  }
}

void main() {
  group('VideoCallController meeting lifecycle', () {
    test('endMeetingForEveryone calls endCall once and marks endedByHost',
        () async {
      final api = _FakeVideoCallApi();
      final controller = VideoCallController(
        projectId: 7,
        callId: 40,
        projectName: 'OrbiTask',
        api: api,
      );

      await controller.endMeetingForEveryone();
      // Duplicate call should be a no-op
      await controller.endMeetingForEveryone();

      expect(api.endCalls, 1);
      expect(controller.endedByHost, isTrue);
      expect(controller.hasLeft, isTrue);
      expect(controller.isMeetingEnded, isTrue);

      controller.dispose();
    });

    test('endMeetingForEveryone failure does not mark hasLeft', () async {
      final api = _FakeVideoCallApi()..shouldFailEnd = true;
      final controller = VideoCallController(
        projectId: 7,
        callId: 40,
        projectName: 'OrbiTask',
        api: api,
      );

      await expectLater(
        () => controller.endMeetingForEveryone(),
        throwsA(anything),
      );

      expect(api.endCalls, 1);
      expect(controller.hasLeft, isFalse);
      expect(controller.endedByHost, isFalse);
      expect(controller.isLeaving, isFalse);

      controller.dispose();
    });

    test('leaveMeeting calls leaveCall without ending for everyone', () async {
      final api = _FakeVideoCallApi();
      final controller = VideoCallController(
        projectId: 7,
        callId: 40,
        projectName: 'OrbiTask',
        api: api,
      );

      await controller.leaveMeeting();
      await controller.leaveMeeting();

      expect(api.leaveCalls, 1);
      expect(api.endCalls, 0);
      expect(controller.hasLeft, isTrue);
      expect(controller.endedByHost, isFalse);

      controller.dispose();
    });
  });

  group('ParticipantController pin & full-screen state', () {
    test('toggles pin, full-screen, and clears on disconnect', () {
      final pc = ParticipantController();

      pc.togglePinParticipant('user_1');
      expect(pc.pinnedParticipantIdentity, 'user_1');

      pc.togglePinParticipant('user_1');
      expect(pc.pinnedParticipantIdentity, isNull);

      pc.pinParticipant('user_2');
      pc.enterFullScreen('user_2');
      expect(pc.pinnedParticipantIdentity, 'user_2');
      expect(pc.fullScreenParticipantIdentity, 'user_2');

      pc.handleParticipantDisconnected('user_2');
      expect(pc.pinnedParticipantIdentity, isNull);
      expect(pc.fullScreenParticipantIdentity, isNull);

      pc.dispose();
    });
  });

  group('MeetingLobbyScreen postCall state', () {
    Widget buildTestApp(Widget child) {
      return MaterialApp(
        theme: ThemeData.light(),
        home: child,
      );
    }

    testWidgets('hides Rejoin Meeting when ended by host', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const MeetingLobbyScreen.postCall(
            projectId: 7,
            projectName: 'OrbiTask',
            meeting: MeetingModel(
              id: 40,
              projectId: 7,
              title: 'Sprint Sync',
              status: MeetingStatus.ended,
            ),
            endedByHost: true,
            callDuration: Duration(minutes: 5, seconds: 12),
          ),
        ),
      );

      expect(find.text('Meeting Ended'), findsOneWidget);
      expect(find.text('Back to Workspace'), findsOneWidget);
      expect(find.text('Rejoin Meeting'), findsNothing);
      expect(find.text('Duration: 5m 12s'), findsOneWidget);
    });

    testWidgets('shows Rejoin Meeting when participant left normally',
        (tester) async {
      final api = _FakeVideoCallApi()..returnEndedOnJoin = true;

      await tester.pumpWidget(
        buildTestApp(
          MeetingLobbyScreen.postCall(
            projectId: 7,
            projectName: 'OrbiTask',
            meeting: const MeetingModel(
              id: 40,
              projectId: 7,
              title: 'Sprint Sync',
              status: MeetingStatus.active,
            ),
            endedByHost: false,
            endedRemotely: false,
            api: api,
          ),
        ),
      );

      expect(find.text('You Left the Meeting'), findsOneWidget);
      expect(find.text('Rejoin Meeting'), findsOneWidget);
      expect(find.text('Back to Workspace'), findsOneWidget);

      await tester.tap(find.text('Rejoin Meeting'));
      await tester.pumpAndSettle();

      expect(api.joinCalls, 1);
      // Since returnEndedOnJoin=true, Rejoin should now be hidden
      expect(find.text('Rejoin Meeting'), findsNothing);
    });
  });
}
