import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// A transparent drag area that lets you move the window by dragging it.
/// Place this at the very top of your screen's Stack.
class WindowDragArea extends StatelessWidget {
  final Widget child;

  const WindowDragArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (_) => windowManager.startDragging(),
      onDoubleTap: () => windowManager.isFullScreen().then((fs) {
        windowManager.setFullScreen(!fs);
      }),
      child: child,
    );
  }
}

/// Floating window control buttons (minimize, fullscreen, close).
/// Place this inside a Stack, positioned at top-right.
class WindowControlButtons extends StatelessWidget {
  final Color? backgroundColor;

  const WindowControlButtons({super.key, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Colors.transparent;
    return Container(
      decoration: BoxDecoration(color: bg),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _WindowButton(
            icon: Icons.minimize,
            tooltip: 'Minimize',
            onPressed: () => windowManager.minimize(),
          ),
          _WindowButton(
            icon: Icons.crop_square,
            tooltip: 'Toggle Fullscreen',
            onPressed: () => windowManager.isFullScreen().then((fs) {
              windowManager.setFullScreen(!fs);
            }),
          ),
          _WindowButton(
            icon: Icons.close,
            tooltip: 'Close',
            hoverColor: const Color(0xFFE60012),
            onPressed: () => windowManager.close(),
          ),
        ],
      ),
    );
  }
}

class _WindowButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? hoverColor;

  const _WindowButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.hoverColor,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverBg = widget.hoverColor ?? Colors.white.withValues(alpha: 0.1);

    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 46,
            height: 32,
            color: _isHovered ? hoverBg : Colors.transparent,
            child: Icon(
              widget.icon,
              color: _isHovered
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
              size: 16,
            ),
          ),
        ),
      ),
    );
  }
}

/// A pre-built top bar that combines drag area + window controls.
/// Use this as the top-most element in your screen's Stack.
///
/// [showBackButton] - optional back button on the left
/// [middle] - optional widget in the center (e.g. title)
/// [onBack] - callback for back button
class WindowTitleBar extends StatelessWidget {
  final bool showBackButton;
  final Widget? middle;
  final VoidCallback? onBack;

  const WindowTitleBar({
    super.key,
    this.showBackButton = false,
    this.middle,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return WindowDragArea(
      child: Container(
        height: 40,
        color: Colors.transparent,
        child: Row(
          children: [
            // Left: back button or spacer
            if (showBackButton && onBack != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onTap: onBack,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: 12),

            // Center
            if (middle != null)
              Expanded(child: Center(child: middle!))
            else
              const Spacer(),

            // Right: window controls
            const WindowControlButtons(),
          ],
        ),
      ),
    );
  }
}
