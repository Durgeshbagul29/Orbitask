import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import 'package:projectchat/core/utils/app_toast.dart';
import '../../models/wiki_page_model.dart';
import '../../services/wiki_service.dart';
import 'widgets/wiki_color_picker_widget.dart';
import 'widgets/wiki_icon_picker_dialog.dart';
import 'widgets/wiki_page_appearance_card.dart';
import 'widgets/wiki_page_editor_card.dart';
import 'widgets/wiki_page_revision_summary_field.dart';
import 'widgets/wiki_page_title_field.dart';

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
          WikiPageAppearanceCard(
            selectedIcon: _selectedIcon,
            selectedCoverColor: _selectedCoverColor,
            selectedParentId: _selectedParentId,
            isPinned: _isPinned,
            isEditing: isEditing,
            treeNodes: widget.treeNodes,
            existingPageId: widget.existingPage?.id,
            onIconTap: _showIconPicker,
            onColorSelected: (hex) => setState(() => _selectedCoverColor = hex),
            onParentChanged: (val) => setState(() => _selectedParentId = val),
            onPinnedChanged: (val) => setState(() => _isPinned = val),
          ),
          const SizedBox(height: 16),
          WikiPageTitleField(controller: _titleController),
          const SizedBox(height: 16),
          WikiPageEditorCard(
            activeTab: _activeTab,
            coverColor: coverColor,
            bodyController: _bodyController,
            onTabChanged: (tab) => setState(() => _activeTab = tab),
            onInsertPrefix: (prefix) => _insertMarkdown(prefix),
            onInsertWrap: (prefix, suffix) => _insertMarkdown(prefix, suffix),
          ),
          const SizedBox(height: 16),
          if (isEditing) ...[
            WikiPageRevisionSummaryField(controller: _summaryController),
          ],
        ],
      ),
    );
  }
}
