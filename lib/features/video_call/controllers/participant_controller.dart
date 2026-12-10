import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';

import '../models/call_participant_model.dart';

/// Manages merged LiveKit + backend participants, active speakers, hand-raises,
/// and participant display metadata for an active meeting.
class ParticipantController extends ChangeNotifier {
  final Map<int, CallParticipantModel> _backendParticipants = {};
  final Set<String> _raisedHandIdentities = {};
  final Set<String> _activeSpeakerIdentities = {};
  String? _pinnedParticipantIdentity;
  String? _fullScreenParticipantIdentity;
  String? _lastActiveSpeakerIdentity;
  Room? _room;
  bool _localHandRaised = false;
  bool _disposed = false;

  bool get localHandRaised => _localHandRaised;
  Set<String> get activeSpeakerIdentities =>
      Set.unmodifiable(_activeSpeakerIdentities);
  String? get pinnedParticipantIdentity => _pinnedParticipantIdentity;
  String? get fullScreenParticipantIdentity => _fullScreenParticipantIdentity;
  String? get lastActiveSpeakerIdentity => _lastActiveSpeakerIdentity;

  void attachRoom(Room? room) {
    _room = room;
    _safeNotify();
  }

  void setLocalHandRaised(bool raised) {
    _localHandRaised = raised;
    _safeNotify();
  }

  void setRemoteHandRaised(String identity, bool raised) {
    if (identity.isEmpty) return;
    if (raised) {
      _raisedHandIdentities.add(identity);
    } else {
      _raisedHandIdentities.remove(identity);
    }
    _safeNotify();
  }

  void updateActiveSpeakers(List<Participant> speakers) {
    final next = speakers.map((s) => s.identity).toSet();
    final changed = next.length != _activeSpeakerIdentities.length ||
        !_activeSpeakerIdentities.containsAll(next);
    if (!changed) return;

    _activeSpeakerIdentities
      ..clear()
      ..addAll(next);
    if (speakers.isNotEmpty) {
      _lastActiveSpeakerIdentity = speakers.first.identity;
    }
    _safeNotify();
  }

  void pinParticipant(String identity) {
    if (identity.isEmpty || _pinnedParticipantIdentity == identity) return;
    _pinnedParticipantIdentity = identity;
    _safeNotify();
  }

  void unpinParticipant() {
    if (_pinnedParticipantIdentity == null) return;
    _pinnedParticipantIdentity = null;
    _safeNotify();
  }

  void togglePinParticipant(String identity) {
    if (_pinnedParticipantIdentity == identity) {
      unpinParticipant();
    } else {
      pinParticipant(identity);
    }
  }

  void enterFullScreen(String identity) {
    if (identity.isEmpty || _fullScreenParticipantIdentity == identity) return;
    _fullScreenParticipantIdentity = identity;
    _safeNotify();
  }

  void exitFullScreen() {
    if (_fullScreenParticipantIdentity == null) return;
    _fullScreenParticipantIdentity = null;
    _safeNotify();
  }

  void toggleFullScreen(String identity) {
    if (_fullScreenParticipantIdentity == identity) {
      exitFullScreen();
    } else {
      enterFullScreen(identity);
    }
  }

  void handleParticipantDisconnected(String identity) {
    bool changed = false;
    if (_pinnedParticipantIdentity == identity) {
      _pinnedParticipantIdentity = null;
      changed = true;
    }
    if (_fullScreenParticipantIdentity == identity) {
      _fullScreenParticipantIdentity = null;
      changed = true;
    }
    if (_activeSpeakerIdentities.remove(identity)) {
      changed = true;
    }
    if (_lastActiveSpeakerIdentity == identity) {
      _lastActiveSpeakerIdentity = null;
    }
    if (changed) _safeNotify();
  }

  Participant? findParticipantByIdentity(String? identity) {
    if (identity == null || identity.isEmpty) return null;
    for (final p in participants) {
      if (p.identity == identity) return p;
    }
    return null;
  }

  Participant? get pinnedParticipant {
    final p = findParticipantByIdentity(_pinnedParticipantIdentity);
    if (p == null && _pinnedParticipantIdentity != null) {
      _pinnedParticipantIdentity = null;
    }
    return p;
  }

  Participant? get fullScreenParticipant {
    final p = findParticipantByIdentity(_fullScreenParticipantIdentity);
    if (p == null && _fullScreenParticipantIdentity != null) {
      _fullScreenParticipantIdentity = null;
    }
    return p;
  }

  void syncBackendParticipants(List<CallParticipantModel> list,
      {bool syncHandRaise = false}) {
    for (final p in list) {
      _backendParticipants[p.userId] = p;
      if (syncHandRaise && p.isHandRaised) {
        _raisedHandIdentities.add(p.livekitIdentity ?? p.userId.toString());
      }
    }
    _safeNotify();
  }

  void removeBackendParticipant(int userId) {
    final removed = _backendParticipants.remove(userId);
    if (removed != null && removed.livekitIdentity != null) {
      _raisedHandIdentities.remove(removed.livekitIdentity);
    }
    _raisedHandIdentities.remove(userId.toString());
    _safeNotify();
  }

  CallParticipantModel? backendMetaByUserId(int userId) =>
      _backendParticipants[userId];

  List<Participant> get participants {
    final r = _room;
    if (r == null) return const [];
    final list = <Participant>[];
    if (r.localParticipant != null) {
      list.add(r.localParticipant!);
    }
    list.addAll(r.remoteParticipants.values);
    return list;
  }

  int get count => participants.length;

  bool isHandRaised(Participant p) {
    if (p is LocalParticipant) return _localHandRaised;
    return _raisedHandIdentities.contains(p.identity);
  }

  bool isSpeaking(Participant p) {
    return p.isSpeaking || _activeSpeakerIdentities.contains(p.identity);
  }

  bool isScreenSharing(Participant p) {
    for (final pub in p.videoTrackPublications) {
      if (pub.source == TrackSource.screenShareVideo &&
          pub.track != null &&
          !pub.muted) {
        return true;
      }
    }
    return false;
  }

  CallParticipantModel? backendMetaFor(Participant p) {
    final parsedId = int.tryParse(p.identity);
    if (parsedId != null && _backendParticipants.containsKey(parsedId)) {
      return _backendParticipants[parsedId];
    }
    return _backendParticipants.values
        .where((m) => m.livekitIdentity == p.identity)
        .firstOrNull;
  }

  String displayNameFor(Participant p) {
    final meta = backendMetaFor(p);
    if (meta != null && meta.name.isNotEmpty) return meta.name;
    if (p.name.isNotEmpty) return p.name;
    return 'Participant';
  }

  void clear() {
    _room = null;
    _backendParticipants.clear();
    _raisedHandIdentities.clear();
    _activeSpeakerIdentities.clear();
    _pinnedParticipantIdentity = null;
    _fullScreenParticipantIdentity = null;
    _lastActiveSpeakerIdentity = null;
    _localHandRaised = false;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
