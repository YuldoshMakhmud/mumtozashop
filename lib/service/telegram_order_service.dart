import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Yangi buyurtma haqida admin'ga Telegram orqali xabar beradi:
/// chek rasmi + buyurtma tafsilotlari (rasm izohida).
///
/// DIQQAT: bot tokeni ilova ichida turibdi (oldingi versiyalardagidek).
/// Uni serverga (Cloud Functions, Blaze tarifi) ko'chirish rejalashtirilgan.
class TelegramOrderService {
  static const String _botToken =
      "7638672112:AAGig6lcWULWUsns9zMBO8okByQ575oVaQ0";
  static const String _chatId = "65529959";

  // Telegram rasm izohi 1024 belgidan oshmasligi kerak
  static const int _captionLimit = 1000;

  Uri _method(String name) =>
      Uri.parse("https://api.telegram.org/bot$_botToken/$name");

  /// Chek rasmini izoh bilan yuboradi. Rasm yuborilmasa, hech bo'lmasa
  /// matnni yuboradi. Natija: true — admin xabarni oldi.
  Future<bool> sendOrder({
    required String text,
    Uint8List? receiptBytes,
  }) async {
    if (receiptBytes != null) {
      try {
        final caption = text.length > _captionLimit
            ? "${text.substring(0, _captionLimit - 1)}…"
            : text;
        final request = http.MultipartRequest("POST", _method("sendPhoto"))
          ..fields["chat_id"] = _chatId
          ..fields["caption"] = caption
          ..files.add(
            http.MultipartFile.fromBytes(
              "photo",
              receiptBytes,
              filename: "receipt.jpg",
            ),
          );
        final response = await request.send().timeout(
          const Duration(seconds: 40),
        );
        if (response.statusCode == 200) return true;
      } catch (_) {
        // pastda matn bilan qayta urinamiz
      }
    }

    try {
      final response = await http
          .post(
            _method("sendMessage"),
            body: {"chat_id": _chatId, "text": text},
          )
          .timeout(const Duration(seconds: 20));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
