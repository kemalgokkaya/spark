import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ActionButtons extends StatefulWidget {
  final VoidCallback onPass;
  final VoidCallback onSuperLike;
  final VoidCallback onLike;

  const ActionButtons({
    super.key,
    required this.onPass,
    required this.onSuperLike,
    required this.onLike,
  });

  @override
  State<ActionButtons> createState() => _ActionButtonsState();
}

class _ActionButtonsState extends State<ActionButtons> {
  int _pressedButton = -1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Dislike — red, large
          _buildNeumorphicButton(
            icon: Icons.close_rounded,
            iconColor: const Color(0xFFFF4458),
            size: 64,
            onTap: widget.onPass,
          ),
          // Super Like — teal, small
          _buildNeumorphicButton(
            icon: Icons.star_rounded,
            iconColor: const Color(0xFF00D4B8),
            size: 52,
            onTap: widget.onSuperLike,
          ),
          // Like — green heart, large (as per user request: Color(0xFF00C48C))
          _buildNeumorphicButton(
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFF00C48C),
            size: 64,
            onTap: widget.onLike,
          ),
        ],
      ),
    );
  }

  Widget _buildNeumorphicButton({
    required IconData icon,
    required Color iconColor,
    required double size,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressedButton = icon.codePoint),
      onTapUp: (_) {
        setState(() => _pressedButton = -1);
        HapticFeedback.mediumImpact();
        onTap();
      },
      onTapCancel: () => setState(() => _pressedButton = -1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOutQuart,
        width: size,
        height: size,
        transform: Matrix4.identity()
          ..scale(_pressedButton == icon.codePoint ? 0.95 : 1.0),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: _pressedButton == icon.codePoint
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(2, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(6, 6),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.9),
                    blurRadius: 20,
                    offset: const Offset(-6, -6),
                  ),
                ],
        ),
        child: Icon(icon, color: iconColor, size: size * 0.42),
      ),
    );
  }
}
