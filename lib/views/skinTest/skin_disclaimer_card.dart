import 'package:flutter/material.dart';

import '../../skinTest/skin_questions.dart';

/// "Bu AI natijasi, aniq natijani kosmetolog/dermatolog beradi" ogohlantirishi.
class SkinDisclaimerCard extends StatelessWidget {
  final String lang;

  const SkinDisclaimerCard({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skinText("disclaimer_title", lang),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  skinText("disclaimer", lang),
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Colors.brown.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
