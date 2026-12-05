import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/features/project/models/project_member_model.dart';

class CreateTaskMemberAvatar extends StatelessWidget {
  final ProjectMemberModel member;
  final double size;

  const CreateTaskMemberAvatar({
    super.key,
    required this.member,
    this.size = 30,
  });

  @override
  Widget build(BuildContext context) {
    if (member.avatarUrl != null && member.avatarUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.network(
          member.avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildInitialsAvatar(),
        ),
      );
    }
    return _buildInitialsAvatar();
  }

  Widget _buildInitialsAvatar() {
    Color bgColor;
    if (member.avatarColor != null && member.avatarColor!.isNotEmpty) {
      try {
        bgColor =
            Color(int.parse(member.avatarColor!.replaceFirst('#', '0xFF')));
      } catch (_) {
        bgColor = colorForName(member.name);
      }
    } else {
      bgColor = colorForName(member.name);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        member.initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
        ),
      ),
    );
  }
}

void showCreateTaskAssigneePickerSheet({
  required BuildContext context,
  required List<ProjectMemberModel> projectMembers,
  required int? selectedAssigneeId,
  required bool isLoadingMembers,
  required void Function(ProjectMemberModel? member) onSelected,
}) {
  final c = context.colors;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      String query = '';
      return StatefulBuilder(
        builder: (context, setModalState) {
          final filtered = projectMembers.where((m) {
            if (query.trim().isEmpty) return true;
            final q = query.toLowerCase().trim();
            return m.name.toLowerCase().contains(q) ||
                m.email.toLowerCase().contains(q) ||
                m.title.toLowerCase().contains(q);
          }).toList();

          return Container(
            height: MediaQuery.of(context).size.height * 0.65,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Text(
                          'Assign Task To',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search members...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        filled: true,
                        fillColor: c.pageBg,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: c.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: c.border),
                        ),
                      ),
                      onChanged: (val) => setModalState(() => query = val),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: c.border.withAlpha(128),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.person_off_outlined,
                                size: 18, color: c.textMuted),
                          ),
                          title: Text(
                            'Unassigned',
                            style: TextStyle(
                              color: c.textPrimary,
                              fontWeight: selectedAssigneeId == null
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          trailing: selectedAssigneeId == null
                              ? Icon(Icons.check_circle_rounded,
                                  color: c.accentStrong, size: 20)
                              : null,
                          onTap: () {
                            onSelected(null);
                            Navigator.pop(context);
                          },
                        ),
                        const Divider(height: 1),
                        if (isLoadingMembers)
                          const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Center(
                                child: CircularProgressIndicator(
                                    strokeWidth: 2)),
                          )
                        else if (filtered.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Center(
                              child: Text(
                                'No team members found',
                                style: TextStyle(
                                    color: c.textMuted, fontSize: 13),
                              ),
                            ),
                          )
                        else
                          ...filtered.map((member) {
                            final isSelected = selectedAssigneeId == member.id;
                            return ListTile(
                              leading: CreateTaskMemberAvatar(
                                member: member,
                                size: 36,
                              ),
                              title: Text(
                                member.name,
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                member.title.isNotEmpty
                                    ? member.title
                                    : member.role,
                                style: TextStyle(
                                    color: c.textMuted, fontSize: 12),
                              ),
                              trailing: isSelected
                                  ? Icon(Icons.check_circle_rounded,
                                      color: c.accentStrong, size: 20)
                                  : null,
                              onTap: () {
                                onSelected(member);
                                Navigator.pop(context);
                              },
                            );
                          }),
                      ],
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
