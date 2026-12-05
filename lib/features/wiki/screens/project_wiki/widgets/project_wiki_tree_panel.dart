import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';
import 'wiki_tree_item_widget.dart';

/// Scrollable tree panel rendering the full wiki document hierarchy.
class ProjectWikiTreePanel extends StatelessWidget {
  final List<WikiTreeNode> tree;
  final bool Function(int nodeId) isExpanded;
  final ValueChanged<int> onToggleExpand;
  final ValueChanged<WikiTreeNode> onSelectNode;
  final ValueChanged<WikiTreeNode> onAddSubPage;
  final ValueChanged<WikiTreeNode> onTogglePin;
  final ValueChanged<WikiTreeNode> onToggleLock;
  final ValueChanged<WikiTreeNode> onDelete;

  const ProjectWikiTreePanel({
    super.key,
    required this.tree,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onSelectNode,
    required this.onAddSubPage,
    required this.onTogglePin,
    required this.onToggleLock,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border.withAlpha(40)),
      ),
      child: Column(
        children: tree.map((node) {
          return WikiTreeItemWidget(
            node: node,
            level: 0,
            isExpanded: isExpanded(node.id),
            onToggleExpand: onToggleExpand,
            onSelectNode: onSelectNode,
            onAddSubPage: onAddSubPage,
            onTogglePin: onTogglePin,
            onToggleLock: onToggleLock,
            onDelete: onDelete,
          );
        }).toList(),
      ),
    );
  }
}
