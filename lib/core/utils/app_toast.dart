import 'dart:async';
import 'package:flutter/material.dart';

enum _ToastType { success, error, info, warning }

class AppToast {
  AppToast._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  static void success(String message) => _show(message, _ToastType.success);
  static void error(String message) => _show(message, _ToastType.error);
  static void info(String message) => _show(message, _ToastType.info);
  static void warning(String message) => _show(message, _ToastType.warning);

  static void _show(String message, _ToastType type) {
    _dismissTimer?.cancel();
    _currentEntry?.remove();
    _currentEntry = null;

    final context = navigatorKey.currentContext;
    final overlay = navigatorKey.currentState?.overlay;

    if (overlay != null && context != null) {
      final entry = OverlayEntry(
        builder: (ctx) => _ToastWidget(
          message: message,
          type: type,
          onDismiss: () {
            _dismissTimer?.cancel();
            _currentEntry?.remove();
            _currentEntry = null;
          },
        ),
      );

      _currentEntry = entry;
      overlay.insert(entry);

      _dismissTimer = Timer(const Duration(milliseconds: 2500), () {
        _currentEntry?.remove();
        _currentEntry = null;
      });
    }
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final _ToastType type;
  final VoidCallback onDismiss;

  const _ToastWidget({
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    IconData icon;

    switch (widget.type) {
      case _ToastType.success:
        bg = const Color(0xFF209D77);
        icon = Icons.check_circle_rounded;
        break;
      case _ToastType.error:
        bg = const Color(0xFFD8434B);
        icon = Icons.error_outline_rounded;
        break;
      case _ToastType.info:
        bg = const Color(0xFF3A7BD5);
        icon = Icons.info_outline_rounded;
        break;
      case _ToastType.warning:
        bg = const Color(0xFFE08A2E);
        icon = Icons.warning_amber_rounded;
        break;
    }

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 24,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _offset,
          child: FadeTransition(
            opacity: _opacity,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(40),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
