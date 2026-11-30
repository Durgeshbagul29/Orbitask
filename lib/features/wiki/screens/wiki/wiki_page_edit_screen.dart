import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../models/wiki_page_model.dart';
import '../../services/wiki_service.dart';
import 'widgets/wiki_color_picker_widget.dart';
import 'widgets/wiki_icon_picker_dialog.dart';

/// Document Editor Screen for Creating or Updating Wiki Pages
class WikiPageEditScreen extends StatefulWidget {
  final dynamic projectId;
  final WikiPageDetail? existingPage;
  final int? parentId;
  final List<WikiTreeNode>? treeNodes;

  const WikiPageEditScreen({
    super.key,
    required this.projectId,
    this.existingPage,
    this.parentId,
    this.treeNodes,
  });

  @override
  State<WikiPageEditScreen> createState() => _WikiPageEditScreenState();
}

class _WikiPageEditScreenState extends State<WikiPageEditScreen> {
  final WikiService _wikiService = const WikiService();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final TextEditingController _summaryController;

  late String _selectedIcon;
  late String _selectedCoverColor;
  int? _selectedParentId;
  bool _isPinned = false;
  bool _isSaving = false;
  int _activeTab = 0; // 0 = Write, 1 = Preview

  bool get isEditing => widget.existingPage != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingPage?.title ?? '');
    _bodyController =
        TextEditingController(text: widget.existingPage?.body ?? '');
    _summaryController = TextEditingController();

    _selectedIcon = widget.existingPage?.icon ?? '📄';
    _selectedCoverColor = widget.existingPage?.coverColor ?? '#6D5BD0';
    _selectedParentId = widget.existingPage?.parentId ?? widget.parentId;
    _isPinned = widget.existingPage?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _insertMarkdown(String prefix, [String suffix = '']) {
    final text = _bodyController.text;
    final selection = _bodyController.selection;
    final start = selection.start;
    final end = selection.end;

    if (start < 0 || end < 0) {
      _bodyController.text = '$text$prefix$suffix';
      _bodyController.selection =
          TextSelection.collapsed(offset: _bodyController.text.length);
      return;
    }

    final selectedText = text.substring(start, end);
    final replacement = '$prefix$selectedText$suffix';
    final newText = text.replaceRange(start, end, replacement);
    _bodyController.text = newText;
    _bodyController.selection = TextSelection(
      baseOffset: start + prefix.length,
      extentOffset: start + prefix.length + selectedText.length,
    );
  }

  void _showIconPicker() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (_) => WikiIconPickerDialog(selectedIcon: _selectedIcon),
    );
    if (picked != null && mounted) {
      setState(() => _selectedIcon = picked);
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty) {
      AppToast.warning('Please enter a document title');
      return;
    }

    if (body.isEmpty) {
      AppToast.warning('Please write some content for the document');
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (isEditing) {
        await _wikiService.updateWikiPage(
          projectId: widget.projectId,
          wikiPageId: widget.existingPage!.id,
          title: title,
          body: body,
          summary: _summaryController.text.trim(),
          icon: _selectedIcon,
          coverColor: _selectedCoverColor,
        );
        AppToast.success('Document updated successfully');
      } else {
        await _wikiService.createWikiPage(
          projectId: widget.projectId,
          title: title,
          body: body,
          parentId: _selectedParentId,
          icon: _selectedIcon,
          coverColor: _selectedCoverColor,
          isPinned: _isPinned,
        );
        AppToast.success('Document created successfully');
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      AppToast.error('Failed to save document: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  List<DropdownMenuItem<int?>> _buildParentDropdownItems() {
    final items = <DropdownMenuItem<int?>>[
      const DropdownMenuItem<int?>(
        value: null,
        child: Text('None (Root Document)'),
      ),
    ];

    void addNodes(List<WikiTreeNode> nodes, int level) {
      for (final n in nodes) {
        if (isEditing && n.id == widget.existingPage!.id) continue;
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

    if (widget.treeNodes != null) {
      addNodes(widget.treeNodes!, 0);
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final coverColor =
        WikiColorPickerWidget.parseHex(_selectedCoverColor, fallback: c.accent);

    return Scaffold(
      backgroundColor: c.pageBg,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Document' : 'New Document',
          style: const TextStyle(
              fontFamily: 'Sora', fontWeight: FontWeight.w700, fontSize: 16),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: coverColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded, size: 16),
              label: Text(
                isEditing ? 'Save' : 'Publish',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // Icon & Cover Color Card
          Container(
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
                      onTap: _showIconPicker,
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
                            child: Text(_selectedIcon,
                                style: const TextStyle(fontSize: 26)),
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
                            selectedColorHex: _selectedCoverColor,
                            onColorSelected: (hex) =>
                                setState(() => _selectedCoverColor = hex),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Parent document selector (if tree nodes provided)
                if (widget.treeNodes != null &&
                    widget.treeNodes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  const Text(
                    'Parent Page (Hierarchy)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    initialValue: _selectedParentId,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: c.surface,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: c.border.withAlpha(50)),
                      ),
                    ),
                    items: _buildParentDropdownItems(),
                    onChanged: (val) => setState(() => _selectedParentId = val),
                  ),
                ],

                // Pinned checkbox (for new pages)
                if (!isEditing) ...[
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: _isPinned,
                    onChanged: (val) =>
                        setState(() => _isPinned = val ?? false),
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
          ),
          const SizedBox(height: 16),

          // Title input
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withAlpha(50)),
            ),
            child: TextField(
              controller: _titleController,
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: 'Document Title...',
                hintStyle: TextStyle(
                    color: c.textMuted,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Write / Preview Tabs & Quick formatting toolbar
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border.withAlpha(50)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tab switcher (Write vs Preview)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _activeTab = 0),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _activeTab == 0
                                  ? c.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _activeTab == 0
                                  ? [
                                      BoxShadow(
                                          color: Colors.black.withAlpha(10),
                                          blurRadius: 4)
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.edit_note_rounded,
                                  size: 16,
                                  color: _activeTab == 0
                                      ? coverColor
                                      : c.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Write Markdown',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _activeTab == 0
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: _activeTab == 0
                                        ? coverColor
                                        : c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _activeTab = 1),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _activeTab == 1
                                  ? c.surface
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _activeTab == 1
                                  ? [
                                      BoxShadow(
                                          color: Colors.black.withAlpha(10),
                                          blurRadius: 4)
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.visibility_rounded,
                                  size: 16,
                                  color: _activeTab == 1
                                      ? coverColor
                                      : c.textMuted,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Live Preview',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _activeTab == 1
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: _activeTab == 1
                                        ? coverColor
                                        : c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Markdown quick toolbar (only shown in Write tab)
                if (_activeTab == 0)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        _buildToolBtn('H1', () => _insertMarkdown('# ')),
                        _buildToolBtn('H2', () => _insertMarkdown('## ')),
                        _buildToolBtn('H3', () => _insertMarkdown('### ')),
                        _buildToolIcon(Icons.format_bold_rounded,
                            () => _insertMarkdown('**', '**')),
                        _buildToolIcon(Icons.format_italic_rounded,
                            () => _insertMarkdown('*', '*')),
                        _buildToolIcon(Icons.format_list_bulleted_rounded,
                            () => _insertMarkdown('- ')),
                        _buildToolIcon(Icons.format_list_numbered_rounded,
                            () => _insertMarkdown('1. ')),
                        _buildToolIcon(Icons.code_rounded,
                            () => _insertMarkdown('```\n', '\n```')),
                        _buildToolIcon(Icons.format_quote_rounded,
                            () => _insertMarkdown('> ')),
                        _buildToolIcon(Icons.link_rounded,
                            () => _insertMarkdown('[link title](', ')')),
                        _buildToolIcon(Icons.check_box_outlined,
                            () => _insertMarkdown('- [ ] ')),
                      ],
                    ),
                  ),

                const Divider(height: 1),

                // Editor / Preview Body
                if (_activeTab == 0)
                  TextField(
                    controller: _bodyController,
                    maxLines: 16,
                    style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 14, height: 1.5),
                    decoration: InputDecoration(
                      hintText:
                          '# Architecture Overview\n\nWrite your document using Markdown...',
                      hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  )
                else
                  Container(
                    constraints: const BoxConstraints(minHeight: 280),
                    padding: const EdgeInsets.all(16),
                    child: MarkdownBody(
                      data: _bodyController.text.trim().isNotEmpty
                          ? _bodyController.text
                          : '_Nothing to preview yet._',
                      styleSheet:
                          MarkdownStyleSheet.fromTheme(Theme.of(context)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Revision Summary Note (when editing)
          if (isEditing) ...[
            Container(
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.border.withAlpha(50)),
              ),
              child: TextField(
                controller: _summaryController,
                decoration: InputDecoration(
                  labelText: 'Revision Summary (Optional)',
                  labelStyle: TextStyle(color: c.textMuted, fontSize: 13),
                  hintText: 'e.g., Updated API endpoints and setup guide',
                  hintStyle: TextStyle(color: c.textMuted, fontSize: 12),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToolBtn(String label, VoidCallback onTap) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: c.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildToolIcon(IconData icon, VoidCallback onTap) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Icon(icon, size: 17, color: c.textPrimary),
      ),
    );
  }
}
