import 'package:cloud_firestore/cloud_firestore.dart';

/// To'lov uchun karta ma'lumotlari. Admin panelning "Payment" sahifasida
/// o'zgartiriladi va Firestore'dagi settings/payment hujjatida saqlanadi.
class PaymentSettingsModel {
  final String cardNumber;
  final String cardType;
  final String cardHolder;

  const PaymentSettingsModel({
    required this.cardNumber,
    required this.cardType,
    required this.cardHolder,
  });

  /// Hujjat hali yaratilmagan yoki o'qib bo'lmaganda ko'rsatiladigan karta
  /// (admin paneldan birinchi marta saqlanguncha ishlatilgan raqam).
  static const PaymentSettingsModel fallback = PaymentSettingsModel(
    cardNumber: "5614 6810 1284 4944",
    cardType: "UZCARD",
    cardHolder: "Yuldosheva",
  );

  static DocumentReference<Map<String, dynamic>> get doc =>
      FirebaseFirestore.instance.collection("settings").doc("payment");

  factory PaymentSettingsModel.fromJson(Map<String, dynamic>? json) {
    final number = (json?["card_number"] ?? "").toString().trim();
    if (number.isEmpty) return fallback;
    return PaymentSettingsModel(
      cardNumber: number,
      cardType: (json?["card_type"] ?? "").toString().trim(),
      cardHolder: (json?["card_holder"] ?? "").toString().trim(),
    );
  }

  /// Nusxalash uchun: faqat raqamlar
  String get digitsOnly => cardNumber.replaceAll(RegExp(r"\D"), "");
}
