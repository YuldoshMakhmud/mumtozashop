import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../models/skin_result_model.dart';
import '../../skinTest/skin_questions.dart';
import '../../viewModel/skin_analysis_view_model.dart';
import 'skin_disclaimer_card.dart';

const Color skinPink = Color(0xFFDD5D79);

class SkinTestIntroPage extends StatefulWidget {
  const SkinTestIntroPage({super.key});

  @override
  State<SkinTestIntroPage> createState() => _SkinTestIntroPageState();
}

class _SkinTestIntroPageState extends State<SkinTestIntroPage> {
  late Future<SkinResultModel?> lastResultFuture;

  @override
  void initState() {
    super.initState();
    lastResultFuture = SkinAnalysisViewModel().fetchLastResult();
  }

  @override
  Widget build(BuildContext context) {
    final lang = skinLang(context.locale.languageCode);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: skinPink,
        foregroundColor: Colors.white,
        title: Text(skinText("home_title", lang)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            const Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: Color(0xFFFFE4EC),
                child: Icon(Icons.face_retouching_natural, size: 48, color: skinPink),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              skinText("intro_body", lang),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 20),
            SkinDisclaimerCard(lang: lang),
            const SizedBox(height: 24),
            FutureBuilder<SkinResultModel?>(
              future: lastResultFuture,
              builder: (context, snapshot) {
                final last = snapshot.data;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: skinPink,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          "/skin_test_questions",
                        ),
                        child: Text(
                          skinText(last == null ? "start" : "retake", lang),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    if (last != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: skinPink,
                            side: const BorderSide(color: skinPink),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.pushNamed(
                            context,
                            "/skin_test_result",
                            arguments: last,
                          ),
                          child: Text(
                            skinText("last_result", lang),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
