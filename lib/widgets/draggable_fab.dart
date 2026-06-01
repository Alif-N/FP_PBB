import 'package:flutter/material.dart';
import 'package:fp_pbb/theme/app_theme.dart';

class DraggableFab extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String? tooltip;
  final EdgeInsets safeArea;

  const DraggableFab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add,
    this.tooltip,
    this.safeArea = const EdgeInsets.only(
      left: 12,
      right: 12,
      top: 80,
      bottom: 24,
    ),
  });

  @override
  State<DraggableFab> createState() => _DraggableFabState();
}

class _DraggableFabState extends State<DraggableFab> {
  static const double _fabSize = 58;

  Offset? _position;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        _position ??= Offset(
          width - _fabSize - 20,
          height - _fabSize - widget.safeArea.bottom,
        );

        return Stack(
          children: [
            Positioned(
              left: _position!.dx,
              top: _position!.dy,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onPressed,
                onPanUpdate: (details) {
                  setState(() {
                    final next = _position! + details.delta;
                    _position = Offset(
                      next.dx.clamp(
                        widget.safeArea.left,
                        width - _fabSize - widget.safeArea.right,
                      ),
                      next.dy.clamp(
                        widget.safeArea.top,
                        height - _fabSize - widget.safeArea.bottom,
                      ),
                    );
                  });
                },
                child: Tooltip(
                  message: widget.tooltip ?? '',
                  child: Container(
                    width: _fabSize,
                    height: _fabSize,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 26),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}