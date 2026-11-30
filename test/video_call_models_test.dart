import 'package:flutter_test/flutter_test.dart';
import 'package:projectchat/features/video_call/controllers/participant_controller.dart';
import 'package:projectchat/features/video_call/models/call_message_model.dart';
import 'package:projectchat/features/video_call/models/call_participant_model.dart';
import 'package:projectchat/features/video_call/models/call_reaction_model.dart';
import 'package:projectchat/features/video_call/models/meeting_model.dart';
import 'package:projectchat/features/video_call/models/video_call_model.dart';
import 'package:projectchat/features/video_call/services/call_lifecycle_service.dart';
import 'package:projectchat/features/video_call/services/call_realtime_service.dart';

void main() {
  group('Video Call Models', () {
    test('VideoCallSessionModel parses start/join response', () {
      final json = {
        'data': {
          'call': {
            'id': 42,
            'project_id': 7,
            'title': 'Daily Engineering Standup',
            'status': 'active',
            'host_id': 3,
            'host': {'id': 3, 'name': 'Alice'},
            'participants_count': 2,
          },
          'token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxIn0.sig',
          'livekitUrl': 'wss://livekit.example.com',
        }
      };

      final session = VideoCallSessionModel.fromJson(json);
      expect(session.call.id, 42);
      expect(session.call.projectId, 7);
      expect(session.call.title, 'Daily Engineering Standup');
      expect(session.call.status, MeetingStatus.active);
      expect(session.call.hostName, 'Alice');
      expect(session.hasValidCredentials, isTrue);
      expect(session.livekitUrl, 'wss://livekit.example.com');
    });

    test('ProjectMeetingsResponse groups flat calls list properly', () {
      final json = {
        'data': [
          {'id': 1, 'project_id': 1, 'title': 'Live Sync', 'status': 'active'},
          {
            'id': 2,
            'project_id': 1,
            'title': 'Sprint Plan',
            'status': 'scheduled',
            'duration_minutes': 45,
          },
          {'id': 3, 'project_id': 1, 'title': 'Old Sync', 'status': 'ended'},
        ],
      };

      final resp = ProjectMeetingsResponse.fromJson(json);
      expect(resp.active.length, 1);
      expect(resp.upcoming.length, 1);
      expect(resp.history.length, 1);
      expect(resp.upcoming.first.durationMinutes, 45);
    });

    test('CallParticipantModel and CallMessageModel parse nested user objects',
        () {
      final p = CallParticipantModel.fromJson({
        'user_id': 10,
        'is_host': true,
        'is_muted': false,
        'is_hand_raised': true,
        'user': {'id': 10, 'name': 'Bob Smith', 'role': 'manager'},
      });
      expect(p.userId, 10);
      expect(p.name, 'Bob Smith');
      expect(p.initials, 'BS');
      expect(p.isHost, isTrue);
      expect(p.isHandRaised, isTrue);

      final msg = CallMessageModel.fromJson({
        'id': 99,
        'call_id': 42,
        'body': 'Sharing screen now',
        'user': {'id': 10, 'name': 'Bob Smith'},
      });
      expect(msg.id, 99);
      expect(msg.callId, 42);
      expect(msg.senderName, 'Bob Smith');
      expect(msg.body, 'Sharing screen now');
    });

    test('CallReactionOption maps backend reaction keys to emojis', () {
      expect(CallReactionOption.emojiForKey('thumbs_up'), '👍');
      expect(CallReactionOption.emojiForKey('clap'), '👏');
      expect(CallReactionOption.emojiForKey('heart'), '❤️');
      expect(CallReactionOption.emojiForKey('laugh'), '😂');
      expect(CallReactionOption.emojiForKey('celebrate'), '🎉');
      expect(CallReactionOption.emojiForKey('custom'), 'custom');
    });

    test('ParticipantController syncs and removes backend participants', () {
      final controller = ParticipantController();
      controller.syncBackendParticipants([
        const CallParticipantModel(
          userId: 7,
          name: 'Jane Doe',
          isHost: true,
          isHandRaised: true,
          livekitIdentity: '7',
        ),
      ], syncHandRaise: true);

      expect(controller.backendMetaByUserId(7)?.name, 'Jane Doe');
      expect(controller.backendMetaByUserId(7)?.isHost, isTrue);

      controller.removeBackendParticipant(7);
      expect(controller.backendMetaByUserId(7), isNull);
      controller.dispose();
    });

    test('CallLifecycleService prevents duplicate cleanup execution', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      int cleanupCalls = 0;
      String? capturedReason;

      await CallLifecycleService.instance.registerActiveMeeting(
        callId: 101,
        projectId: 5,
        cleanupHandler: (reason) async {
          cleanupCalls++;
          capturedReason = reason;
        },
      );

      expect(CallLifecycleService.instance.hasActiveMeeting, isTrue);
      expect(CallLifecycleService.instance.activeCallId, 101);

      await Future.wait([
        CallLifecycleService.instance.cleanupActiveMeeting(
          reason: 'app_task_removed',
        ),
        CallLifecycleService.instance.cleanupActiveMeeting(
          reason: 'user_left',
        ),
      ]);

      expect(cleanupCalls, 1);
      expect(capturedReason, 'app_task_removed');
      expect(CallLifecycleService.instance.hasActiveMeeting, isFalse);
      expect(CallLifecycleService.instance.lastCleanupReason, 'app_task_removed');
    });

    test('IncomingCallEvent resolves projectId from fallback channel id', () {
      final event = IncomingCallEvent.fromJson(
        {
          'call': {
            'id': 34,
            'title': 'Instant Sync',
            'host': {'id': 2, 'name': 'Alice'},
          },
        },
        fallbackProjectId: 9,
      );

      expect(event.callId, 34);
      expect(event.projectId, 9);
      expect(event.title, 'Instant Sync');
      expect(event.hostName, 'Alice');
    });
  });
}
