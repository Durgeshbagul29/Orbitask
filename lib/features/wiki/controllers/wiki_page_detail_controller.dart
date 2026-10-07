import 'package:flutter/foundation.dart';
import '../models/wiki_page_model.dart';
import '../models/wiki_revision_model.dart';
import '../services/wiki_service.dart';

/// Controller for single Wiki Document reader, revisions, pin/lock toggles
class WikiPageDetailController extends ChangeNotifier {
  final dynamic projectId;
  final dynamic wikiPageId;
  final WikiService _wikiService;

  WikiPageDetailController({
    required this.projectId,
    required this.wikiPageId,
    WikiService? wikiService,
  }) : _wikiService = wikiService ?? const WikiService();

  WikiPageDetail? _pageDetail;
  bool _isLoading = false;
  String? _errorMessage;

  List<WikiRevision> _revisions = [];
  bool _isLoadingRevisions = false;
  String? _revisionsError;

  WikiPageDetail? get pageDetail => _pageDetail;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<WikiRevision> get revisions => _revisions;
  bool get isLoadingRevisions => _isLoadingRevisions;
  String? get revisionsError => _revisionsError;

  Future<void> fetchDetails({bool isRefresh = false}) async {
    if (!isRefresh && _pageDetail == null) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final detail =
          await _wikiService.getWikiPageDetails(projectId, wikiPageId);
      _pageDetail = detail;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('[WikiPageDetailController] Error fetching page: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> togglePin() async {
    try {
      final newState = await _wikiService.togglePin(projectId, wikiPageId);
      if (_pageDetail != null) {
        _pageDetail = _pageDetail!.copyWith(isPinned: newState);
        notifyListeners();
      }
      return newState;
    } catch (e) {
      debugPrint('[WikiPageDetailController] Error toggling pin: $e');
      rethrow;
    }
  }

  Future<bool> toggleLock() async {
    try {
      final newState = await _wikiService.toggleLock(projectId, wikiPageId);
      if (_pageDetail != null) {
        _pageDetail = _pageDetail!.copyWith(isLocked: newState);
        notifyListeners();
      }
      return newState;
    } catch (e) {
      debugPrint('[WikiPageDetailController] Error toggling lock: $e');
      rethrow;
    }
  }

  Future<void> fetchRevisions() async {
    _isLoadingRevisions = true;
    _revisionsError = null;
    notifyListeners();

    try {
      final list = await _wikiService.getRevisions(projectId, wikiPageId);
      _revisions = list;
    } catch (e) {
      _revisionsError = e.toString().replaceAll('Exception: ', '');
      debugPrint('[WikiPageDetailController] Error fetching revisions: $e');
    } finally {
      _isLoadingRevisions = false;
      notifyListeners();
    }
  }

  Future<void> restoreRevision(int revisionId) async {
    try {
      await _wikiService.restoreRevision(projectId, wikiPageId, revisionId);
      await fetchDetails(isRefresh: true);
      await fetchRevisions();
    } catch (e) {
      debugPrint('[WikiPageDetailController] Error restoring revision: $e');
      rethrow;
    }
  }

  Future<void> deletePage() async {
    try {
      await _wikiService.deleteWikiPage(projectId, wikiPageId);
    } catch (e) {
      debugPrint('[WikiPageDetailController] Error deleting page: $e');
      rethrow;
    }
  }
}
