import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';
import '../../wiki_page_edit/widgets/wiki_color_picker_widget.dart';

/// Recursive Tree Node Widget representing a nested document in the Wiki hierarchy
class WikiTreeItemWidget extends StatelessWidget {
  final WikiTreeNode node;
  final int level;
  final bool isExpanded;
  final ValueChanged<int> onToggleExpand;
  final ValueChanged<WikiTreeNode> onSelectNode;
  final ValueChanged<WikiTreeNode> onAddSubPage;
  final ValueChanged<WikiTreeNode> onTogglePin;
  final ValueChanged<WikiTreeNode> onToggleLock;
  final ValueChanged<WikiTreeNode> onDelete;

  const WikiTreeItemWidget({
    super.key,
    required this.node,
    this.level = 0,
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
    final hasChildren = node.children.isNotEmpty;
    final coverColor =
        WikiColorPickerWidget.parseHex(node.coverColor, fallback: c.accent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onSelectNode(node),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              8.0 + (level * 18.0),
              6.0,
              8.0,
              6.0,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                // Expand / Collapse Chevron or Spacer
                if (hasChildren)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggleExpand(node.id),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_right_rounded,
                        size: 20,
                        color: c.textMuted,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 20),

                // Icon / Emoji with cover tint background
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: coverColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(7),
                    border:
                        Border.all(color: coverColor.withAlpha(60), width: 0.8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    node.icon,
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                const SizedBox(width: 10),

                // Title
                Expanded(
                  child: Text(
                    node.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: level == 0 ? 14 : 13,
                      fontWeight:
                          level == 0 ? FontWeight.w600 : FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ),

                // Pinned pill / icon
                if (node.isPinned) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.push_pin_rounded, size: 14, color: c.accent),
                ],

                // Locked badge / icon
                if (node.isLocked) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.lock_rounded, size: 14, color: c.secondary),
                ],

                // Actions 3-dot popup menu
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded,
                      size: 18, color: c.textMuted),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  color: c.surface,
                  onSelected: (val) {
                    switch (val) {
                      case 'open':
                        onSelectNode(node);
                        break;
                      case 'subpage':
                        onAddSubPage(node);
                        break;
                      case 'pin':
                        onTogglePin(node);
                        break;
                      case 'lock':
                        onToggleLock(node);
                        break;
                      case 'delete':
                        onDelete(node);
                        break;
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'open',
                      child: Row(
                        children: [
                          Icon(Icons.open_in_new_rounded,
                              size: 16, color: c.textPrimary),
                          const SizedBox(width: 10),
                          const Text('Open Document',
                              style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'subpage',
                      child: Row(
                        children: [
                          Icon(Icons.add_circle_outline_rounded,
                              size: 16, color: c.accent),
                          const SizedBox(width: 10),
                          const Text('Add Sub-page',
                              style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'pin',
                      child: Row(
                        children: [
                          Icon(
                            node.isPinned
                                ? Icons.push_pin_outlined
                                : Icons.push_pin_rounded,
                            size: 16,
                            color: c.accent,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            node.isPinned ? 'Unpin Document' : 'Pin to Top',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'lock',
                      child: Row(
                        children: [
                          Icon(
                            node.isLocked
                                ? Icons.lock_open_rounded
                                : Icons.lock_outline_rounded,
                            size: 16,
                            color: c.secondary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            node.isLocked ? 'Unlock Document' : 'Lock Document',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded,
                              size: 16, color: c.danger),
                          const SizedBox(width: 10),
                          Text(
                            'Delete Page',
                            style: TextStyle(fontSize: 13, color: c.danger),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Recursive children if expanded
        if (hasChildren && isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 6.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: node.children.map((child) {
                return WikiTreeItemWidget(
                  node: child,
                  level: level + 1,
                  isExpanded: isExpanded,
                  onToggleExpand: onToggleExpand,
                  onSelectNode: onSelectNode,
                  onAddSubPage: onAddSubPage,
                  onTogglePin: onTogglePin,
                  onToggleLock: onToggleLock,
                  onDelete: onDelete,
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
