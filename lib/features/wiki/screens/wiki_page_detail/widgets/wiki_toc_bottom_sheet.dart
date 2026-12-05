import 'package:flutter/material.dart';
import 'package:projectchat/core/theme/app_theme.dart';
import '../../../models/wiki_page_model.dart';

/// Bottom sheet displaying the Table of Contents for a Wiki document.
class WikiTocBottomSheet extends StatelessWidget {
  final List<WikiTocItem> toc;

  const WikiTocBottomSheet({super.key, required this.toc});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.format_list_bulleted_rounded, size: 20),
                SizedBox(width: 8),
                Text(
                  'Table of Contents',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...toc.map((item) {
              return Padding(
                padding: EdgeInsets.only(
                  left: ((item.level - 1) * 16.0).clamp(0, 48),
                  top: 6,
                  bottom: 6,
                ),
                child: Row(
                  children: [
                    Icon(Icons.arrow_right_rounded,
                        size: 18, color: c.accent),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
