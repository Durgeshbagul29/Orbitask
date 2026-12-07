import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../controllers/user_details_controller.dart';
import '../settings/widgets/settings_shimmer_loader.dart';
import 'widgets/user_details_app_bar.dart';
import 'widgets/user_details_content.dart';
import 'widgets/user_details_error_view.dart';

/// Reusable User Details Screen for viewing any user's profile, task stats, projects, and activities
class UserDetailsScreen extends StatefulWidget {
  final dynamic userId;
  final String? userName;

  const UserDetailsScreen({
    super.key,
    required this.userId,
    this.userName,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  late final UserDetailsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = UserDetailsController(userId: widget.userId);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final title =
            _controller.user?.name ?? widget.userName ?? 'User Profile';

        return Scaffold(
          backgroundColor: c.pageBg,
          appBar: UserDetailsAppBar(
            title: title,
            isLoading: _controller.isLoading,
            onRefresh: _controller.refresh,
          ),
          body: _buildBody(),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading && _controller.userDetails == null) {
      return const UserDetailsShimmerLoader();
    }

    if (_controller.errorMessage != null && _controller.userDetails == null) {
      return UserDetailsErrorView(
        errorMessage: _controller.errorMessage!,
        onRetry: _controller.refresh,
      );
    }

    final user = _controller.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return UserDetailsContent(
      user: user,
      taskStats: _controller.taskStats,
      projects: _controller.projects,
      activities: _controller.activities,
      onRefresh: _controller.refresh,
    );
  }
}
