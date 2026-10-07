import 'package:flutter/foundation.dart';
import '../models/wiki_page_model.dart';
import '../services/wiki_service.dart';

/// Controller for Project Wiki Explorer & Tree View
class ProjectWikiController extends ChangeNotifier {
  final dynamic projectId;
  final WikiService _wikiService;

  ProjectWikiController({
    required this.projectId,
    WikiService? wikiService,
  }) : _wikiService = wikiService ?? const WikiService();

  ProjectWikiResponse? _wikiResponse;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  final Set<int> _expandedNodeIds = <int>{};

  ProjectWikiResponse? get wikiResponse => _wikiResponse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  Set<int> get expandedNodeIds => _expandedNodeIds;

  List<WikiTreeNode> get tree => _wikiResponse?.tree ?? [];
  List<WikiPageSummary> get pinnedPages => _wikiResponse?.pinned ?? [];
  int get totalPages => _wikiResponse?.totalPages ?? 0;

  bool isNodeExpanded(int id) => _expandedNodeIds.contains(id);

  void toggleNodeExpanded(int id) {
    if (_expandedNodeIds.contains(id)) {
      _expandedNodeIds.remove(id);
    } else {
      _expandedNodeIds.add(id);
    }
    notifyListeners();
  }

  void expandAll() {
    void collectIds(List<WikiTreeNode> nodes) {
      for (final n in nodes) {
        if (n.children.isNotEmpty) {
          _expandedNodeIds.add(n.id);
          collectIds(n.children);
        }
      }
    }

    collectIds(tree);
    notifyListeners();
  }

  void collapseAll() {
    _expandedNodeIds.clear();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Filters tree based on search query
  List<WikiTreeNode> get filteredTree {
    if (_searchQuery.trim().isEmpty) return tree;
    final query = _searchQuery.toLowerCase().trim();

    WikiTreeNode? filterNode(WikiTreeNode node) {
      final titleMatch = node.title.toLowerCase().contains(query);
      final matchingChildren = <WikiTreeNode>[];

      for (final child in node.children) {
        final filteredChild = filterNode(child);
        if (filteredChild != null) {
          matchingChildren.add(filteredChild);
        }
      }

      if (titleMatch || matchingChildren.isNotEmpty) {
        return WikiTreeNode(
          id: node.id,
          projectId: node.projectId,
          parentId: node.parentId,
          title: node.title,
          slug: node.slug,
          icon: node.icon,
          coverColor: node.coverColor,
          body: node.body,
          position: node.position,
          isPinned: node.isPinned,
          isLocked: node.isLocked,
          createdAt: node.createdAt,
          updatedAt: node.updatedAt,
          children: matchingChildren,
          updater: node.updater,
        );
      }
      return null;
    }

    return tree
        .map((node) => filterNode(node))
        .whereType<WikiTreeNode>()
        .toList();
  }

  Future<void> fetchWikiTree({bool isRefresh = false}) async {
    if (!isRefresh && _wikiResponse == null) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _wikiService.getProjectWiki(projectId);
      _wikiResponse = response;
      _errorMessage = null;

      // Expand root nodes by default if they have children
      for (final node in response.tree) {
        if (node.children.isNotEmpty) {
          _expandedNodeIds.add(node.id);
        }
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('[ProjectWikiController] Error fetching tree: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> togglePin(int wikiPageId) async {
    try {
      final newState = await _wikiService.togglePin(projectId, wikiPageId);
      await fetchWikiTree(isRefresh: true);
      return newState;
    } catch (e) {
      debugPrint('[ProjectWikiController] Error toggling pin: $e');
      rethrow;
    }
  }

  Future<bool> toggleLock(int wikiPageId) async {
    try {
      final newState = await _wikiService.toggleLock(projectId, wikiPageId);
      await fetchWikiTree(isRefresh: true);
      return newState;
    } catch (e) {
      debugPrint('[ProjectWikiController] Error toggling lock: $e');
      rethrow;
    }
  }

  Future<void> deletePage(int wikiPageId) async {
    try {
      await _wikiService.deleteWikiPage(projectId, wikiPageId);
      await fetchWikiTree(isRefresh: true);
    } catch (e) {
      debugPrint('[ProjectWikiController] Error deleting page: $e');
      rethrow;
    }
  }
}
