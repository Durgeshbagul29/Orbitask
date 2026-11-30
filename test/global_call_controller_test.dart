import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/video_call/controllers/call_connection_controller.dart';
import 'package:projectchat/features/video_call/controllers/global_call_controller.dart';
import 'package:projectchat/features/video_call/controllers/video_call_controller.dart';
import 'package:projectchat/features/video_call/models/meeting_model.dart';
import 'package:projectchat/features/video_call/models/video_call_model.dart';
import 'package:projectchat/features/video_call/screens/incoming_call/incoming_call_screen.dart';
import 'package:projectchat/features/video_call/services/call_realtime_service.dart';
import 'package:projectchat/features/video_call/services/video_call_api_service.dart';

class _FakeVideoCallApiService extends VideoCallApiService {
  _FakeVideoCallApiService({
    this.callStatus = MeetingStatus.active,
  });

  final MeetingStatus callStatus;
  int detailsCalls = 0;
  int joinCalls = 0;
  int endCalls = 0;
  int leaveCalls = 0;

  @override
  Future<VideoCallSessionModel> getCallDetails({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    detailsCalls++;
    return VideoCallSessionModel(
      call: MeetingModel(
        id: int.tryParse(callId.toString()) ?? 1,
        projectId: int.tryParse(projectId.toString()) ?? 1,
        title: 'Sprint Sync',
        status: callStatus,
      ),
      token: '',
      livekitUrl: '',
    );
  }

  @override
  Future<VideoCallSessionModel> joinCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    joinCalls++;
    return VideoCallSessionModel(
      call: MeetingModel(
        id: int.tryParse(callId.toString()) ?? 1,
        projectId: int.tryParse(projectId.toString()) ?? 1,
        title: 'Sprint Sync',
        status: callStatus,
      ),
      token: 'header.payload.signature',
      livekitUrl: 'wss://livekit.example.com',
    );
  }

  @override
  Future<void> endCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    endCalls++;
  }

  @override
  Future<void> leaveCall({
    required dynamic projectId,
    required dynamic callId,
  }) async {
    leaveCalls++;
  }
}

class _FakeVideoCallController extends ChangeNotifier
    implements VideoCallController {
  _FakeVideoCallController({
    required this.projectId,
    required this.callId,
    required this.projectName,
  });

  @override
  final dynamic projectId;
  @override
  final int callId;
  @override
  final String projectName;

  final Room _fakeRoom = Room();
  bool joinInvoked = false;
  bool? lastMicEnabled;
  bool? lastCameraEnabled;

  @override
  Room? get room => _fakeRoom;

  @override
  String? get fatalError => null;

  @override
  final CallConnectionController connectionController =
      CallConnectionController();

  @override
  Future<void> joinAndConnect({
    required bool enableMicrophone,
    required bool enableCamera,
    CameraPosition cameraPosition = CameraPosition.front,
  }) async {
    joinInvoked = true;
    lastMicEnabled = enableMicrophone;
    lastCameraEnabled = enableCamera;
  }

  @override
  Future<void> leaveMeeting() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  IncomingCallEvent makeEvent({
    int callId = 77,
    int projectId = 12,
    int hostId = 99,
    String projectName = 'OrbiTask Mobile',
  }) {
    return IncomingCallEvent(
      callId: callId,
      projectId: projectId,
      projectName: projectName,
      title: 'Sprint Sync',
      callType: 'Video Call',
      hostId: hostId,
      hostName: 'Alex Mercer',
    );
  }

  group('GlobalCallController', () {
    test('handles incoming call and suppresses duplicate call IDs', () {
      final controller = GlobalCallController(
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      final event = makeEvent(callId: 101);
      controller.handleIncomingCall(event);

      expect(controller.state, GlobalCallState.incoming);
      expect(controller.isOverlayVisible, isTrue);
      expect(controller.activeCallId, 101);

      // Duplicate delivery for same callId
      controller.handleIncomingCall(makeEvent(callId: 101));
      expect(controller.state, GlobalCallState.incoming);
      expect(controller.activeCallId, 101);
    });

    test('ignores calls started by the current user', () {
      final controller = GlobalCallController(
        currentUserIdProvider: () => 99,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 102, hostId: 99));
      expect(controller.state, GlobalCallState.idle);
      expect(controller.isOverlayVisible, isFalse);
    });

    test('decline dismisses overlay locally without calling endCall', () async {
      final api = _FakeVideoCallApiService();
      int unsubscribedId = 0;

      final controller = GlobalCallController(
        api: api,
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (id) async => unsubscribedId = id,
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 103));
      expect(controller.isOverlayVisible, isTrue);

      await controller.declineIncomingCall();

      expect(controller.state, GlobalCallState.idle);
      expect(controller.isOverlayVisible, isFalse);
      expect(controller.activeCallId, isNull);
      expect(unsubscribedId, 103);
      expect(api.endCalls, 0);
      expect(api.leaveCalls, 0);

      // Re-delivery of same callId after decline stays suppressed
      controller.handleIncomingCall(makeEvent(callId: 103));
      expect(controller.isOverlayVisible, isFalse);
    });

    test('caller cancellation dismisses ringing overlay', () {
      final controller = GlobalCallController(
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 104));
      expect(controller.isOverlayVisible, isTrue);

      controller.handleCallEnded(104);
      expect(controller.isOverlayVisible, isFalse);
      expect(controller.state, GlobalCallState.idle);
      expect(controller.activeCallId, isNull);
    });

    test('ringing expiration dismisses overlay after timeout', () async {
      final controller = GlobalCallController(
        ringingTimeout: const Duration(milliseconds: 30),
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 105));
      expect(controller.isOverlayVisible, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(controller.isOverlayVisible, isFalse);
      expect(controller.state, GlobalCallState.idle);
    });

    test('accept validates active call, joins API, connects without auto-media, and navigates', () async {
      final api = _FakeVideoCallApiService();
      late _FakeVideoCallController fakeCallController;
      int navigatedCount = 0;

      final controller = GlobalCallController(
        api: api,
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        controllerFactory: ({
          required projectId,
          required callId,
          required projectName,
          required session,
        }) {
          fakeCallController = _FakeVideoCallController(
            projectId: projectId,
            callId: callId,
            projectName: projectName,
          );
          return fakeCallController;
        },
        videoCallNavigator: ({
          required event,
          required session,
          required controller,
        }) async {
          navigatedCount++;
        },
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 106, projectId: 22));

      // Trigger concurrent accepts -> only one join call should run
      await Future.wait([
        controller.acceptIncomingCall(),
        controller.acceptIncomingCall(),
      ]);

      expect(api.detailsCalls, 1);
      expect(api.joinCalls, 1);
      expect(fakeCallController.joinInvoked, isTrue);
      expect(fakeCallController.lastMicEnabled, isFalse);
      expect(fakeCallController.lastCameraEnabled, isFalse);
      expect(navigatedCount, 1);
      expect(controller.state, GlobalCallState.connected);
      expect(controller.isOverlayVisible, isFalse);

      controller.onVideoCallScreenClosed(106);
      expect(controller.state, GlobalCallState.idle);
      expect(controller.activeCallId, isNull);
    });

    test('accept aborts cleanly when call has already ended', () async {
      final endedApi = _FakeVideoCallApiService(callStatus: MeetingStatus.ended);
      String? infoMsg;

      final controller = GlobalCallController(
        api: endedApi,
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (m) => infoMsg = m,
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 108, projectId: 22));
      await controller.acceptIncomingCall();

      expect(endedApi.detailsCalls, 1);
      expect(endedApi.joinCalls, 0);
      expect(controller.isOverlayVisible, isFalse);
      expect(controller.state, GlobalCallState.idle);
      expect(infoMsg, contains('ended'));
    });

    test('does not show overlay if receiver is already in an active meeting', () {
      String? infoMessage;
      final controller = GlobalCallController(
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => true,
        activeLifecycleCallIdProvider: () => 50,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (msg) => infoMessage = msg,
        showErrorToast: (_) {},
      );

      controller.handleIncomingCall(makeEvent(callId: 107));
      expect(controller.isOverlayVisible, isFalse);
      expect(infoMessage, contains('Alex Mercer'));
    });

    testWidgets('IncomingCallOverlayHost renders overlay above active screen and preserves it on decline', (tester) async {
      final controller = GlobalCallController(
        currentUserIdProvider: () => 5,
        isLoggedInProvider: () => true,
        hasActiveMeetingProvider: () => false,
        activeLifecycleCallIdProvider: () => null,
        subscribeIncomingCallChannel: (_) async {},
        unsubscribeIncomingCallChannel: (_) async {},
        showInfoToast: (_) {},
        showErrorToast: (_) {},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppColors.light, Brightness.light),
          home: IncomingCallOverlayHost(
            controller: controller,
            child: const Scaffold(
              body: Center(child: Text('Dashboard Underlying Screen')),
            ),
          ),
        ),
      );

      expect(find.text('Dashboard Underlying Screen'), findsOneWidget);
      expect(find.byType(IncomingCallScreen), findsNothing);

      controller.handleIncomingCall(
        makeEvent(callId: 201, projectName: 'Alpha Project'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));

      expect(find.byType(IncomingCallScreen), findsOneWidget);
      expect(find.text('Alex Mercer'), findsOneWidget);
      expect(find.text('Alpha Project'), findsOneWidget);
      expect(find.text('Sprint Sync'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);

      await tester.tap(find.text('Decline'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(IncomingCallScreen), findsNothing);
      expect(find.text('Dashboard Underlying Screen'), findsOneWidget);
    });
  });
}
