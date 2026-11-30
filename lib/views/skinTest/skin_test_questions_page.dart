import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../skinTest/skin_questions.dart';
import '../../viewModel/skin_analysis_view_model.dart';
import 'skin_test_intro_page.dart';

class SkinTestQuestionsPage extends StatefulWidget {
  const SkinTestQuestionsPage({super.key});

  @override
  State<SkinTestQuestionsPage> createState() => _SkinTestQuestionsPageState();
}

class _SkinTestQuestionsPageState extends State<SkinTestQuestionsPage> {
  final Map<String, Set<String>> answers = {};
  int index = 0;
  bool isAnalyzing = false;
  String? errorText;

  SkinQuestion get question => skinQuestions[index];
  bool get isLast => index == skinQuestions.length - 1;
  bool get hasAnswer => (answers[question.id] ?? {}).isNotEmpty;

  void toggle(SkinOption option) {
    setState(() {
      final selected = answers.putIfAbsent(question.id, () => <String>{});
      if (!question.multiSelect) {
        selected
          ..clear()
          ..add(option.id);
        return;
      }
      // "Hech narsa / Bo'lmagan / Bilmayman" boshqa variantlar bilan birga tanlanmaydi
      const exclusive = {"none", "unknown"};
      if (selected.contains(option.id)) {
        selected.remove(option.id);
      } else if (exclusive.contains(option.id)) {
        selected
          ..clear()
          ..add(option.id);
      } else {
        selected
          ..removeAll(exclusive)
          ..add(option.id);
      }
    });
  }

  Future<void> next(String lang) async {
    if (!isLast) {
      setState(() => index++);
      return;
    }

    setState(() {
      isAnalyzing = true;
      errorText = null;
    });

    try {
      final result = await SkinAnalysisViewModel().analyze(
        answers: answers,
        languageCode: lang,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        "/skin_test_result",
        arguments: result,
      );
    } on SkinLimitReachedException {
      if (!mounted) return;
      setState(() {
        isAnalyzing = false;
        errorText = skinText("limit", lang);
      });
    } catch (e) {
      debugPrint("Skin analysis error: $e");
      if (!mounted) return;
      setState(() {
        isAnalyzing = false;
        errorText = skinText("error", lang);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = skinLang(context.locale.languageCode);

    if (isAnalyzing) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: skinPink),
                const SizedBox(height: 24),
                Text(
                  skinText("analyzing", lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final selected = answers[question.id] ?? {};
    final progress = (index + 1) / skinQuestions.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: skinPink,
        foregroundColor: Colors.white,
        title: Text(skinText("home_title", lang)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                skinText("question_of", lang)
                    .replaceAll("{0}", "${index + 1}")
                    .replaceAll("{1}", "${skinQuestions.length}"),
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: skinPink,
                  backgroundColor: const Color(0xFFFFE4EC),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                question.label(lang),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: question.options.map((option) {
                    final isSelected = selected.contains(option.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => toggle(option),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFFE4EC)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? skinPink : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                question.multiSelect
                                    ? (isSelected
                                          ? Icons.check_box
                                          : Icons.check_box_outline_blank)
                                    : (isSelected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked),
                                color: isSelected ? skinPink : Colors.grey,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  option.label(lang),
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (errorText != null) ...[
                Text(
                  errorText!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  if (index > 0)
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: skinPink,
                            side: const BorderSide(color: skinPink),
                          ),
                          onPressed: () => setState(() {
                            index--;
                            errorText = null;
                          }),
                          child: Text(skinText("back", lang)),
                        ),
                      ),
                    ),
                  if (index > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: skinPink,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        onPressed: hasAnswer ? () => next(lang) : null,
                        child: Text(
                          skinText(
                            isLast
                                ? (errorText != null ? "retry" : "finish")
                                : "next",
                            lang,
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
