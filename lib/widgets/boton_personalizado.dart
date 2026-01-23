import 'package:flutter/widgets.dart';

class BotonPersonalizado extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;

  const BotonPersonalizado({super.key, required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF4CAF50),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          texto,
          style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}