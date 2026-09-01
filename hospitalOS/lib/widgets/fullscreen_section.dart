import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FullScreenSection extends StatefulWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final String buttonText;
  final bool textLeft;

  const FullScreenSection({
    super.key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    this.textLeft = true,
  });

  @override
  State<FullScreenSection> createState() => _FullScreenSectionState();
}

class _FullScreenSectionState extends State<FullScreenSection> {
  bool isVisible = false;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return VisibilityDetector(
      key: Key(widget.title),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.25 && !isVisible) {
          setState(() {
            isVisible = true;
          });
        }
      },
      child: SizedBox(
        height: screenHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              widget.imagePath,
              fit: BoxFit.cover,
            ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: widget.textLeft
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  end: widget.textLeft
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  colors: const [
                    Color.fromRGBO(0, 0, 0, 0.75),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: Row(
                children: [
                  if (widget.textLeft)
                    Expanded(
                      child: _animatedContent(),
                    ),

                  const Spacer(),

                  if (!widget.textLeft)
                    Expanded(
                      child: _animatedContent(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _animatedContent() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 700),
      opacity: isVisible ? 1 : 0,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        offset: isVisible
            ? Offset.zero
            : Offset(
                widget.textLeft ? -0.15 : 0.15,
                0,
              ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: widget.textLeft
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(
              widget.title,
              textAlign: widget.textLeft
                  ? TextAlign.left
                  : TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 56,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              widget.subtitle,
              textAlign: widget.textLeft
                  ? TextAlign.left
                  : TextAlign.right,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 20,
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {},
              child: Text(widget.buttonText),
            ),
          ],
        ),
      ),
    );
  }
}