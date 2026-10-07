import 'package:flutter/material.dart';
import 'package:sarachat/core/theme/app_theme.dart';
import 'package:sarachat/dev/mock_data.dart';
import 'package:sarachat/features/wiki/screens/wiki_hub_screen.dart';

/// Search delegate for searching projects, tasks, and files across the workspace
class GlobalSearchDelegate extends SearchDelegate<void> {
  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
              onPressed: () => query = '', icon: const Icon(Icons.clear)),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      );

  @override
  Widget buildResults(BuildContext context) => _buildBody(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildBody(context);

  Widget _buildBody(BuildContext context) {
    final data = MockData.instance;
    if (query.isEmpty) {
      return const Center(
          child: Text('Search projects, tasks, files, and messages'));
    }
    final q = query.toLowerCase();
    final projects =
        data.projects.where((p) => p.name.toLowerCase().contains(q)).toList();
    final tasks =
        data.tasks.where((t) => t.title.toLowerCase().contains(q)).toList();
    final files =
        data.files.where((f) => f.name.toLowerCase().contains(q)).toList();

    if (projects.isEmpty && tasks.isEmpty && files.isEmpty) {
      return const Center(child: Text('No results found'));
    }

    return ListView(
      children: [
        if (projects.isNotEmpty) ...[
          const SearchHeader('Projects'),
          ...projects.map((p) => ListTile(title: Text(p.name))),
        ],
        if (tasks.isNotEmpty) ...[
          const SearchHeader('Tasks'),
          ...tasks.map((t) => ListTile(title: Text(t.title))),
        ],
        if (files.isNotEmpty) ...[
          const SearchHeader('Files'),
          ...files.map((f) => ListTile(title: Text(f.name))),
        ],
        const SearchHeader('Documentation'),
        ListTile(
          leading: const Icon(Icons.auto_stories_rounded),
          title: Text('Search "$query" in Knowledge Base & Wiki'),
          subtitle:
              const Text('Open workspace documentation, architecture & guides'),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          onTap: () {
            close(context, null);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WikiHubScreen()),
            );
          },
        ),
      ],
    );
  }
}

class SearchHeader extends StatelessWidget {
  final String label;
  const SearchHeader(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.colors.textMuted,
        ),
      ),
    );
  }
}
