import 'package:flutter/material.dart';
import '../../../models/media_download_state.dart';

/// WhatsApp-style circular media download / progress / retry action button.
class MediaDownloadButton extends StatelessWidget {
  final MediaDownloadState state;
  final VoidCallback onDownload;
  final VoidCallback? onCancel;
  final String? fileSize;
  final double size;
  final Color? color;
  final Color? backgroundColor;

  const MediaDownloadButton({
    super.key,
    required this.state,
    required this.onDownload,
    this.onCancel,
    this.fileSize,
    this.size = 44,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    switch (state.state) {
      case MediaState.remote:
        return _buildDownloadButton(context);
      case MediaState.downloading:
        return _buildDownloadingButton(context);
      case MediaState.error:
        return _buildRetryButton(context);
      case MediaState.downloaded:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDownloadButton(BuildContext context) {
    final fg = color ?? Colors.white;
    final bg = backgroundColor ?? Colors.black54;

    return GestureDetector(
      onTap: onDownload,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: fg.withAlpha(40), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.arrow_downward_rounded, color: fg, size: size * 0.45),
            if (fileSize != null && fileSize!.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                fileSize!,
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadingButton(BuildContext context) {
    final fg = color ?? Colors.white;
    final bg = backgroundColor ?? Colors.black54;
    final pct = (state.progress * 100).toInt();

    return GestureDetector(
      onTap: onCancel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size * 0.75,
              height: size * 0.75,
              child: CircularProgressIndicator(
                value: state.progress > 0.05 ? state.progress : null,
                strokeWidth: 2.5,
                color: fg,
                backgroundColor: fg.withAlpha(50),
              ),
            ),
            if (state.progress > 0)
              Text(
                '$pct%',
                style: TextStyle(
                  color: fg,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              Icon(Icons.close_rounded, color: fg, size: size * 0.35),
          ],
        ),
      ),
    );
  }

  Widget _buildRetryButton(BuildContext context) {
    final fg = color ?? Colors.white;
    final bg = backgroundColor ?? const Color(0xFFDC2626).withAlpha(200);

    return GestureDetector(
      onTap: onDownload,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, color: fg, size: 14),
            const SizedBox(width: 4),
            Text(
              'Retry',
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
