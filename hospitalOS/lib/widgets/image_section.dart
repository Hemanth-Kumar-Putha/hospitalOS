import 'package:flutter/material.dart';

class ImageSection extends StatelessWidget {
  final String imagePath;
  final String title;
  final String subtitle;
  final String buttonText;
  final bool textLeft;

  const ImageSection({
    super.key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    this.textLeft = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 650,
      width: double.infinity,

      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),

      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin:
                textLeft ? Alignment.centerLeft : Alignment.centerRight,
            end:
                textLeft ? Alignment.centerRight : Alignment.centerLeft,
            colors: const [
              Colors.black87,
              Colors.transparent,
            ],
          ),
        ),

        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 80),

          child: Row(
            children: [

              if (textLeft)
                Expanded(
                  child: _content(),
                ),

              const Spacer(),

              if (!textLeft)
                Expanded(
                  child: _content(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment:
          textLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [

        Text(
          title,
          textAlign: textLeft ? TextAlign.left : TextAlign.right,
          style: const TextStyle(
            fontSize: 54,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 20),

        Text(
          subtitle,
          textAlign: textLeft ? TextAlign.left : TextAlign.right,
          style: const TextStyle(
            fontSize: 20,
            color: Colors.white70,
          ),
        ),

        const SizedBox(height: 30),

        ElevatedButton(
          onPressed: () {},
          child: Text(buttonText),
        ),
      ],
    );
  }
}