import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../models/skin_result_model.dart';
import '../../skinTest/skin_questions.dart';
import 'skin_disclaimer_card.dart';
import 'skin_test_intro_page.dart';

class SkinTestResultPage extends StatelessWidget {
  const SkinTestResultPage({super.key});

  Widget section({
    required IconData icon,
    required Color color,
    required String title,
    required List<String> items,
  }) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: CircleAvatar(radius: 3, backgroundColor: color),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 15, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = skinLang(context.locale.languageCode);
    final result =
        ModalRoute.of(context)!.settings.arguments as SkinResultModel;
    final typeLabel = skinTexts.containsKey("type_${result.skinType}")
        ? skinText("type_${result.skinType}", lang)
        : result.skinType;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      appBar: AppBar(
        backgroundColor: skinPink,
        foregroundColor: Colors.white,
        title: Text(skinText("result_title", lang)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SkinDisclaimerCard(lang: lang),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.pink, Colors.pinkAccent],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    skinText("skin_type", lang),
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    typeLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (result.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      result.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (result.seeSpecialist)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.medical_services_outlined,
                        color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        skinText("see_specialist", lang),
                        style: TextStyle(color: Colors.red.shade800),
                      ),
                    ),
                  ],
                ),
              ),
            section(
              icon: Icons.schedule,
              color: skinPink,
              title: skinText("routine", lang),
              items: result.routine,
            ),
            section(
              icon: Icons.check_circle_outline,
              color: Colors.green.shade600,
              title: skinText("recommended", lang),
              items: result.recommended,
            ),
            section(
              icon: Icons.block,
              color: Colors.orange.shade700,
              title: skinText("avoid", lang),
              items: result.avoid,
            ),
            if (result.shopCategories.isNotEmpty) ...[
              Text(
                skinText("shop_categories", lang),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: result.shopCategories
                    .map(
                      (category) => ActionChip(
                        avatar: const Icon(Icons.shopping_bag_outlined,
                            size: 18, color: skinPink),
                        label: Text(category.trim()),
                        backgroundColor: const Color(0xFFFFE4EC),
                        side: BorderSide.none,
                        onPressed: () => Navigator.pushNamed(
                          context,
                          "/show_specific_products",
                          arguments: {"name": category},
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            SkinDisclaimerCard(lang: lang),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: skinPink,
                  side: const BorderSide(color: skinPink),
                ),
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  "/skin_test_questions",
                ),
                child: Text(skinText("retake", lang)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
