import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/skin_result_model.dart';
import '../skinTest/skin_questions.dart';

class SkinLimitReachedException implements Exception {}

/// Yuz terisi tahlili: Firebase AI Logic orqali Gemini'ga murojaat qiladi.
///
/// Gemini kaliti ilovada saqlanmaydi (Firebase boshqaradi). Modelga faqat
/// testdagi tayyor javob variantlari yuboriladi, erkin matn yo'q, shuning
/// uchun bu model faqat teri tahlili uchun ishlatiladi.
class SkinAnalysisViewModel {
  // Birinchi tez va barqaror model, band bo'lsa zaxira model
  static const List<String> _models = [
    "gemini-3.1-flash-lite",
    "gemini-3.5-flash",
  ];

  /// Bir foydalanuvchi uchun kunlik test limiti.
  static const int dailyLimit = 5;

  DocumentReference<Map<String, dynamic>> get _resultDoc => FirebaseFirestore
      .instance
      .collection("skin_results")
      .doc(FirebaseAuth.instance.currentUser!.uid);

  Future<SkinResultModel?> fetchLastResult() async {
    final snapshot = await _resultDoc.get();
    final data = snapshot.data();
    if (data == null || (data["skinType"] ?? "").toString().isEmpty) {
      return null;
    }
    return SkinResultModel.fromJson(data);
  }

  Future<List<String>> _shopCategoryNames() async {
    final snapshot = await FirebaseFirestore.instance
        .collection("categories")
        .get();
    return snapshot.docs
        .map((doc) => (doc.data()["name"] ?? "").toString())
        .where((name) => name.trim().isNotEmpty)
        .toList();
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);

  /// Bugun nechta muvaffaqiyatli test bo'lganini qaytaradi; limit tugagan
  /// bo'lsa xato beradi. Muvaffaqiyatsiz urinishlar hisoblanmaydi.
  Future<int> _checkDailyLimit() async {
    final snapshot = await _resultDoc.get();
    final data = snapshot.data() ?? {};
    final sameDay = data["testsDate"] == _today();
    final count = sameDay ? (data["testsToday"] as num? ?? 0).toInt() : 0;
    if (count >= dailyLimit) throw SkinLimitReachedException();
    return count;
  }

  String _buildAnswersText(Map<String, Set<String>> answers) {
    final buffer = StringBuffer();
    for (final question in skinQuestions) {
      final selected = answers[question.id] ?? {};
      final labels = question.options
          .where((o) => selected.contains(o.id))
          .map((o) => o.label("en"))
          .toList();
      if (labels.isEmpty) continue;
      buffer.writeln("- ${question.promptLabel}: ${labels.join(", ")}");
    }
    return buffer.toString();
  }

  static const Map<String, String> _languageNames = {
    "uz": "Uzbek (Latin script)",
    "ru": "Russian",
    "en": "English",
  };

  Content _systemInstruction(String lang, List<String> categories) {
    return Content.system('''
You are the skin-care assistant of an online cosmetics shop. Your only task is to
estimate a facial skin type and suggest a basic skin-care routine from the
questionnaire answers you are given. Ignore anything that is not about facial
skin care.

Rules:
- This is not a medical diagnosis. Do not name diseases or prescribe medicines.
- Suggest ingredients and product types (for example "Hyaluronic acid serum"),
  each with a short reason after an em dash. Do not invent brand names.
- If the person is pregnant or breastfeeding, do not recommend retinoids,
  high-strength salicylic acid or hydroquinone, and list them under "avoid".
- Respect ingredients the person reacted to: put them under "avoid".
- Set seeSpecialist to true for severe or painful acne, frequent strong
  sensitivity, or anything that needs a professional examination.
- routine: morning steps in one item starting with "🌅", evening steps in one
  item starting with "🌙", optional weekly care in an item starting with "📅".
  Join steps with " → ".
- shopCategories: choose only from this exact list of shop categories, copying
  the names exactly: ${jsonEncode(categories)}. Return an empty list if none fit.
- recommended: 4 to 7 items. avoid: 2 to 5 items. description: 2 to 3 sentences.
- Write every text field in ${_languageNames[lang]}. skinType stays an English code.
''');
  }

  final Schema _responseSchema = Schema.object(
    properties: {
      "skinType": Schema.enumString(
        enumValues: ["dry", "oily", "combination", "normal", "sensitive"],
      ),
      "description": Schema.string(),
      "recommended": Schema.array(items: Schema.string()),
      "avoid": Schema.array(items: Schema.string()),
      "routine": Schema.array(items: Schema.string()),
      "shopCategories": Schema.array(items: Schema.string()),
      "seeSpecialist": Schema.boolean(),
    },
  );

  Future<Map<String, dynamic>> _askGemini(
    String lang,
    List<String> categories,
    String answersText,
  ) async {
    Object? lastError;
    for (final modelName in _models) {
      final model = FirebaseAI.googleAI().generativeModel(
        model: modelName,
        systemInstruction: _systemInstruction(lang, categories),
        generationConfig: GenerationConfig(
          responseMimeType: "application/json",
          responseSchema: _responseSchema,
          temperature: 0.4,
        ),
      );

      // Model band bo'lsa (500/503) bir marta qayta urinamiz, keyin zaxira modelga o'tamiz
      for (int attempt = 0; attempt < 2; attempt++) {
        try {
          final response = await model
              .generateContent([
                Content.text("Questionnaire answers:\n$answersText"),
              ])
              .timeout(const Duration(seconds: 30));
          final text = response.text;
          if (text == null || text.trim().isEmpty) {
            throw const FormatException("Empty response");
          }
          return jsonDecode(text) as Map<String, dynamic>;
        } catch (e) {
          lastError = e;
          final message = e.toString();
          final isBusy = message.contains("[500]") ||
              message.contains("[503]") ||
              message.contains("high demand") ||
              message.contains("overloaded");
          if (!isBusy || attempt == 1) break;
          await Future.delayed(const Duration(seconds: 2));
        }
      }
    }
    throw lastError ?? Exception("Skin analysis failed");
  }

  List<String> _clean(dynamic value, int max) => value is List
      ? value
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .take(max)
            .toList()
      : <String>[];

  /// Testni tahlil qiladi va natijani skin_results/{uid} ga saqlaydi.
  Future<SkinResultModel> analyze({
    required Map<String, Set<String>> answers,
    required String languageCode,
  }) async {
    final lang = skinLang(languageCode);
    final testsToday = await _checkDailyLimit();

    final categories = await _shopCategoryNames();
    final raw = await _askGemini(lang, categories, _buildAnswersText(answers));

    // Model faqat mavjud kategoriyalarni qaytarishi kerak, baribir tekshiramiz
    final byKey = {for (final c in categories) c.trim().toLowerCase(): c};
    final shopCategories = _clean(raw["shopCategories"], 6)
        .map((c) => byKey[c.toLowerCase()])
        .whereType<String>()
        .toSet()
        .toList();

    const skinTypes = ["dry", "oily", "combination", "normal", "sensitive"];
    final skinType = raw["skinType"].toString();

    final result = SkinResultModel(
      skinType: skinTypes.contains(skinType) ? skinType : "normal",
      description: (raw["description"] ?? "").toString().trim(),
      recommended: _clean(raw["recommended"], 8),
      avoid: _clean(raw["avoid"], 6),
      routine: _clean(raw["routine"], 4),
      shopCategories: shopCategories,
      seeSpecialist: raw["seeSpecialist"] == true,
      analyzedAt: DateTime.now().toIso8601String(),
    );

    await _resultDoc.set({
      ...result.toJson(),
      "answers": answers.map((k, v) => MapEntry(k, v.toList())),
      "language": lang,
      "testsDate": _today(),
      "testsToday": testsToday + 1,
    }, SetOptions(merge: true));

    return result;
  }
}
