import 'package:flutter/material.dart';
import 'package:projectchat/core/error/api_error_handler.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';

import '../../../models/project_member_model.dart';
import '../../../services/project_service.dart';

/// Modal bottom sheet to search, select, and add available members to a project.
/// Calls GET {{baseUrl}}/projects/{{projectId}}/available-members
/// and POST {{baseUrl}}/projects/{{projectId}}/members
class AddProjectMemberSheet extends StatefulWidget {
  final dynamic projectId;
  final String projectName;
  final VoidCallback onMemberAdded;

  const AddProjectMemberSheet({
    super.key,
    required this.projectId,
    required this.projectName,
    required this.onMemberAdded,
  });

  static Future<void> show(
    BuildContext context, {
    required dynamic projectId,
    required String projectName,
    required VoidCallback onMemberAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddProjectMemberSheet(
        projectId: projectId,
        projectName: projectName,
        onMemberAdded: onMemberAdded,
      ),
    );
  }

  @override
  State<AddProjectMemberSheet> createState() => _AddProjectMemberSheetState();
}

class _AddProjectMemberSheetState extends State<AddProjectMemberSheet> {
  final ProjectService _service = const ProjectService();
  final TextEditingController _searchController = TextEditingController();

  List<ProjectMemberModel> _availableMembers = [];
  final Set<int> _selectedMemberIds = {};
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchAvailableMembers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAvailableMembers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final members = await _service.getAvailableMembers(widget.projectId);
      if (mounted) {
        setState(() {
          _availableMembers = members;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = ApiErrorHandler.handle(e).message;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitAddMembers() async {
    if (_selectedMemberIds.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      int successCount = 0;
      String lastMessage = '';

      for (final userId in _selectedMemberIds) {
        try {
          final msg = await _service.addMemberToProject(
            widget.projectId,
            userId,
            role: 'member',
          );
          lastMessage = msg;
          successCount++;
        } catch (e) {
          if (_selectedMemberIds.length == 1) rethrow;
        }
      }

      if (mounted) {
        Navigator.pop(context);
        if (successCount == 1) {
          AppToast.success(
              lastMessage.isNotEmpty ? lastMessage : 'Member added to project');
        } else if (successCount > 1) {
          AppToast.success('Added $successCount members to project');
        }
        widget.onMemberAdded();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppToast.error(ApiErrorHandler.handle(e).message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filteredMembers = _availableMembers.where((m) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase().trim();
      return m.name.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.username.toLowerCase().contains(q) ||
          m.title.toLowerCase().contains(q);
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Drag Handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: c.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Project Members',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _selectedMemberIds.isEmpty
                        ? 'Select team members to add'
                        : '${_selectedMemberIds.length} member${_selectedMemberIds.length == 1 ? '' : 's'} selected',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _selectedMemberIds.isEmpty
                          ? c.textMuted
                          : c.accentStrong,
                      fontWeight: _selectedMemberIds.isEmpty
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.close_rounded, color: c.textMuted, size: 22),
                tooltip: 'Close',
                onPressed: _isSubmitting ? null : () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search Field - Clean seamless background, no green border
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: c.pageBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: _searchController,
              style: TextStyle(fontSize: 13.5, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search by name, title, or @username...',
                hintStyle: TextStyle(fontSize: 13, color: c.textMuted),
                prefixIcon:
                    Icon(Icons.search_rounded, size: 19, color: c.textMuted),
                suffixIcon: _searchQuery.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: Icon(Icons.cancel_rounded,
                            size: 17, color: c.textMuted),
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                fillColor: Colors.transparent,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          const SizedBox(height: 12),

          // Member List Content
          Expanded(
            child: _isLoading
                ? _buildLoadingState(c)
                : _errorMessage != null
                    ? _buildErrorState(c)
                    : filteredMembers.isEmpty
                        ? _buildEmptyState(c)
                        : _buildMemberList(filteredMembers, c),
          ),

          const SizedBox(height: 12),

          // Bottom Action Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting || _selectedMemberIds.isEmpty
                  ? null
                  : _submitAddMembers,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: c.border.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      _selectedMemberIds.isEmpty
                          ? 'Select Members'
                          : _selectedMemberIds.length == 1
                              ? 'Add Member'
                              : 'Add Selected Members (${_selectedMemberIds.length})',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(AppColors c) {
    return ListView.separated(
      itemCount: 5,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: c.border.withValues(alpha: 0.3)),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.pageBg,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 130,
                    height: 12,
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 90,
                    height: 10,
                    decoration: BoxDecoration(
                      color: c.pageBg,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 36, color: Colors.red.withValues(alpha: 0.7)),
            const SizedBox(height: 10),
            Text(
              _errorMessage ?? 'Failed to load available members',
              style: TextStyle(fontSize: 13, color: c.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _fetchAvailableMembers,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppColors c) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _searchQuery.isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              size: 42,
              color: c.textMuted.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 10),
            Text(
              _searchQuery.isNotEmpty
                  ? 'No members matching "$_searchQuery"'
                  : 'All team members are already in this project',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Try searching with a different name or title'
                  : 'There are no other available users to add at this time.',
              style: TextStyle(fontSize: 12, color: c.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberList(List<ProjectMemberModel> members, AppColors c) {
    return ListView.separated(
      itemCount: members.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 58,
        color: c.border.withValues(alpha: 0.35),
      ),
      itemBuilder: (context, index) {
        final member = members[index];
        final isSelected = _selectedMemberIds.contains(member.id);

        return InkWell(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedMemberIds.remove(member.id);
              } else {
                _selectedMemberIds.add(member.id);
              }
            });
          },
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? c.accentSoft.withValues(alpha: 0.4)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 19,
                  backgroundColor: member.color,
                  child: Text(
                    member.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name, Username & Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              member.name,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (member.username.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(
                              '@${member.username}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        member.title.isNotEmpty
                            ? member.title
                            : (member.email.isNotEmpty
                                ? member.email
                                : 'Team Member'),
                        style: TextStyle(
                          fontSize: 12,
                          color: member.title.isNotEmpty
                              ? c.accentStrong
                              : c.textMuted,
                          fontWeight: member.title.isNotEmpty
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Selection Checkbox Indicator
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isSelected ? c.accent : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? c.accent : c.border,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
