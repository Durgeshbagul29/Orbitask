import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/shared/models/user.dart';
import 'package:sarachat/dev/mock_data.dart';
import 'package:sarachat/shared/widgets/avatar.dart';

class MultiSelectAssigneeField extends StatefulWidget {
  final List<String> selectedUserIds;
  final ValueChanged<List<String>> onChanged;
  final String label;
  final String hint;

  const MultiSelectAssigneeField({
    super.key,
    required this.selectedUserIds,
    required this.onChanged,
    this.label = 'Assignees *',
    this.hint = 'Select team members (multiple)...',
  });

  @override
  State<MultiSelectAssigneeField> createState() =>
      _MultiSelectAssigneeFieldState();
}

class _MultiSelectAssigneeFieldState extends State<MultiSelectAssigneeField> {
  final MockData _data = MockData.instance;

  void _openMultiSelectSheet() {
    final List<String> currentSelected = List.from(widget.selectedUserIds);
    final allUsers = _data.users;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final c = context.colors;
            final filteredUsers = allUsers.where((u) {
              if (searchQuery.isEmpty) return true;
              final q = searchQuery.toLowerCase();
              return u.name.toLowerCase().contains(q) ||
                  u.email.toLowerCase().contains(q) ||
                  u.title.toLowerCase().contains(q) ||
                  u.role.label.toLowerCase().contains(q);
            }).toList();

            final allSelected = currentSelected.length == allUsers.length;

            return Container(
              height: MediaQuery.of(context).size.height * 0.72,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    // Handle & Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: c.border,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Select Assignees (${currentSelected.length})',
                                style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setModalState(() {
                                        if (allSelected) {
                                          currentSelected.clear();
                                        } else {
                                          currentSelected.clear();
                                          currentSelected.addAll(
                                              allUsers.map((u) => u.id));
                                        }
                                      });
                                    },
                                    child: Text(allSelected
                                        ? 'Clear All'
                                        : 'Select All'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Search Box
                          TextField(
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Search team members...',
                              prefixIcon: Icon(Icons.search,
                                  size: 18, color: c.textMuted),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              isDense: true,
                            ),
                            onChanged: (val) =>
                                setModalState(() => searchQuery = val.trim()),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),

                    // User Checkbox List
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        itemCount: filteredUsers.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 64),
                        itemBuilder: (context, i) {
                          final user = filteredUsers[i];
                          final isChecked = currentSelected.contains(user.id);

                          return CheckboxListTile(
                            value: isChecked,
                            activeColor: c.accent,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 2),
                            secondary: UserAvatar(user: user, size: 36),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    user.name,
                                    style: TextStyle(
                                      fontWeight: isChecked
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  user.role.emoji,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              '${user.role.label} · ${user.title}',
                              style:
                                  TextStyle(fontSize: 12, color: c.textMuted),
                            ),
                            onChanged: (val) {
                              setModalState(() {
                                if (val == true) {
                                  currentSelected.add(user.id);
                                } else {
                                  currentSelected.remove(user.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),

                    // Bottom Confirm Button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            widget.onChanged(currentSelected);
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            currentSelected.isEmpty
                                ? 'Done (None Selected)'
                                : 'Done (${currentSelected.length} Selected)',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _removeAssignee(String userId) {
    final updated = List<String>.from(widget.selectedUserIds)..remove(userId);
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final allUsers = _data.users;
    final selectedUsers =
        allUsers.where((u) => widget.selectedUserIds.contains(u.id)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            if (selectedUsers.isNotEmpty)
              Text(
                '${selectedUsers.length} Selected',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.accentStrong,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Dropdown Trigger Field
        InkWell(
          onTap: _openMultiSelectSheet,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selectedUsers.isNotEmpty
                    ? c.accent.withAlpha(90)
                    : c.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.group_add_outlined,
                  size: 20,
                  color: selectedUsers.isNotEmpty ? c.accent : c.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: selectedUsers.isEmpty
                      ? Text(
                          widget.hint,
                          style: TextStyle(color: c.textMuted, fontSize: 13.5),
                        )
                      : Text(
                          selectedUsers.map((u) => u.name).join(', '),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: c.textMuted,
                  size: 22,
                ),
              ],
            ),
          ),
        ),

        // Selected User Chips Row
        if (selectedUsers.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: selectedUsers.map((user) {
              return Chip(
                avatar: UserAvatar(user: user, size: 20),
                label: Text(
                  user.name,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
                deleteIcon: const Icon(Icons.close_rounded, size: 14),
                onDeleted: () => _removeAssignee(user.id),
                backgroundColor: c.accentSoft,
                side: BorderSide(color: c.accent.withAlpha(60)),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
