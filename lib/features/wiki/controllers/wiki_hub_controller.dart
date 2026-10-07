import 'package:flutter/foundation.dart';
import '../models/wiki_hub_model.dart';
import '../models/wiki_page_model.dart';
import '../services/wiki_service.dart';

/// Controller for Global Wiki Hub Screen
class WikiHubController extends ChangeNotifier {
  final WikiService _wikiService;

  WikiHubController({WikiService? wikiService})
      : _wikiService = wikiService ?? const WikiService();

  WikiHubData? _hubData;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  WikiHubData? get hubData => _hubData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<WikiProjectHubItem> get filteredProjects {
    if (_hubData == null) return [];
    if (_searchQuery.trim().isEmpty) return _hubData!.projects;
    final query = _searchQuery.toLowerCase().trim();
    return _hubData!.projects
        .where((p) =>
            p.name.toLowerCase().contains(query) ||
            p.description.toLowerCase().contains(query))
        .toList();
  }

  List<WikiPageSummary> get filteredRecentPages {
    if (_hubData == null) return [];
    if (_searchQuery.trim().isEmpty) return _hubData!.recentPages;
    final query = _searchQuery.toLowerCase().trim();
    return _hubData!.recentPages
        .where((p) =>
            p.title.toLowerCase().contains(query) ||
            (p.projectName?.toLowerCase().contains(query) ?? false))
        .toList();
  }

  List<WikiPageSummary> get pinnedPages => _hubData?.pinnedPages ?? [];
  int get totalDocuments => _hubData?.totalDocuments ?? 0;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchHubData({bool isRefresh = false}) async {
    if (!isRefresh && _hubData == null) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final data = await _wikiService.getGlobalWikiHub();
      _hubData = data;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('[WikiHubController] Error fetching wiki hub: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
