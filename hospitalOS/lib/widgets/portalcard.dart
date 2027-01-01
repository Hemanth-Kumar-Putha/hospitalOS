import 'package:flutter/material.dart';

class PortalCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const PortalCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  State<PortalCard> createState() => _PortalCardState();
}

class _PortalCardState extends State<PortalCard> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),

        width: 260,
        height: 320,

        transform: Matrix4.identity()
          ..translate(
            0.0,
            hovering ? -10.0 : 0.0,
          ),

        decoration: BoxDecoration(
          color: const Color(0xFF233132),

          borderRadius: BorderRadius.circular(24),

          border: Border.all(
            color: hovering
                ? const Color(0xFF345F58)
                : const Color(0xFF4A4A56),
            width: 1.5,
          ),

          boxShadow: [
            BoxShadow(
              color: hovering
                  ? const Color(0xFF345F58).withOpacity(0.35)
                  : Colors.black26,
              blurRadius: hovering ? 25 : 10,
            ),
          ],
        ),

        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: widget.onTap,

          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Icon(
                  widget.icon,
                  size: 70,
                  color: const Color(0xFF345F58),
                ),

                const SizedBox(height: 30),

                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}