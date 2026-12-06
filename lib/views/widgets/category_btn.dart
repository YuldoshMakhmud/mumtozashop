import 'dart:convert';

import 'package:flutter/material.dart';

/// Home sahifadagi ixcham kategoriya tugmasi: dumaloq rasm va qisqa nom.
class CategoryBtn extends StatelessWidget {
  final String imageBase64;
  final String name;

  const CategoryBtn({super.key, required this.imageBase64, required this.name});

  @override
  Widget build(BuildContext context) {
    Widget image;
    try {
      image = Image.memory(
        base64Decode(imageBase64),
        fit: BoxFit.contain,
        gaplessPlayback: true,
      );
    } catch (_) {
      image = const Icon(Icons.category_outlined, color: Color(0xFFDD5D79));
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.pushNamed(
          context,
          "/show_specific_products",
          // Nomni o'zgartirmasdan yuboramiz: mahsulotlar kategoriyaga aynan shu nom bilan bog'langan
          arguments: {"name": name},
        );
      },
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 52,
              width: 52,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.pink.shade100),
              ),
              child: ClipOval(child: image),
            ),
            const SizedBox(height: 6),
            Text(
              name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF444444)),
            ),
          ],
        ),
      ),
    );
  }
}
