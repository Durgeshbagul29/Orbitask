import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';
import 'wiki_color_picker_widget.dart';

/// Card containing the document's icon selector, cover color picker,
/// optional parent-page hierarchy dropdown, and pin toggle.
class WikiPageAppearanceCard extends StatelessWidget {
  final String selectedIcon;
  final String selectedCoverColor;
  final int? selectedParentId;
  final bool isPinned;
  final bool isEditing;
  final List<WikiTreeNode>? treeNodes;
  final int? existingPageId;

  final VoidCallback onIconTap;
  final ValueChanged<String> onColorSelected;
  final ValueChanged<int?> onParentChanged;
  final ValueChanged<bool> onPinnedChanged;

  const WikiPageAppearanceCard({
    super.key,
    required this.selectedIcon,
    required this.selectedCoverColor,
    required this.selectedParentId,
    required this.isPinned,
    required this.isEditing,
    this.treeNodes,
    this.existingPageId,
    required this.onIconTap,
    required this.onColorSelected,
    required this.onParentChanged,
    required this.onPinnedChanged,
  });

  List<DropdownMenuItem<int?>> _buildParentDropdownItems() {
    final items = <DropdownMenuItem<int?>>[
      const DropdownMenuItem<int?>(
        value: null,
        child: Text('None (Root Document)'),
      ),
    ];

    void addNodes(List<WikiTreeNode> nodes, int level) {
      for (final n in nodes) {
        if (isEditing && n.id == existingPageId) continue;
        final indent = '  ' * level;
        items.add(
          DropdownMenuItem<int?>(
            value: n.id,
            child: Text('$indent${n.icon} ${n.title}'),
          ),
        );
        if (n.children.isNotEmpty) {
          addNodes(n.children, level + 1);
        }
      }
    }

    if (treeNodes != null) {
      addNodes(treeNodes!, 0);
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final coverColor =
        WikiColorPickerWidget.parseHex(selectedCoverColor, fallback: c.accent);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon selector
              GestureDetector(
                onTap: onIconTap,
                child: Stack(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: coverColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: coverColor.withAlpha(80), width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child:
                          Text(selectedIcon, style: const TextStyle(fontSize: 26)),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: coverColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_rounded,
                            color: Colors.white, size: 10),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Color picker label & palette
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cover Theme Color',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    WikiColorPickerWidget(
                      selectedColorHex: selectedCoverColor,
                      onColorSelected: onColorSelected,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Parent document selector (if tree nodes provided)
          if (treeNodes != null && treeNodes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            const Text(
              'Parent Page (Hierarchy)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            DropdownButtonFormField<int?>(
              initialValue: selectedParentId,
              decoration: InputDecoration(
                filled: true,
                fillColor: c.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: c.border.withAlpha(50)),
                ),
              ),
              items: _buildParentDropdownItems(),
              onChanged: onParentChanged,
            ),
          ],

          // Pinned checkbox (for new pages)
          if (!isEditing) ...[
            const SizedBox(height: 12),
            CheckboxListTile(
              value: isPinned,
              onChanged: (val) => onPinnedChanged(val ?? false),
              title: const Text('Pin this document to top',
                  style: TextStyle(fontSize: 13)),
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: coverColor,
            ),
          ],
        ],
      ),
    );
  }
}
