import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mumtozashop/models/payment_settings_model.dart';
import 'package:mumtozashop/service/telegram_order_service.dart';
import 'package:mumtozashop/viewModel/cart_view_model.dart';
import 'package:mumtozashop/viewModel/order_view_model.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_provider.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  TextEditingController couponTextEditingController = TextEditingController();
  int discountValue = 0;
  String discountString = "";
  Uint8List? _receiptBytes;
  bool _placingOrder = false;

  final OrderViewModel orderViewModel = OrderViewModel();
  final CartViewModel cartViewModel = CartViewModel();

  final TelegramOrderService telegramOrderService = TelegramOrderService();

  final ImagePicker _picker = ImagePicker();

  // Chek rasmi siqiladi (~100–400 KB JPEG): Telegram'ga tez boradi va
  // Firestore hujjatiga (1 MB chegarasi) sig'adi
  static const int _maxReceiptBase64Length = 950000;

  pickReceipt() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;
      setState(() {
        _receiptBytes = bytes;
      });
    }
  }

  String _buildOrderMessage({
    required String orderId,
    required UserProvider userData,
    required CartProvider cartData,
  }) {
    final buffer = StringBuffer()
      ..writeln("🛍 Yangi buyurtma")
      ..writeln("🆔 $orderId")
      ..writeln("👤 ${userData.nameOfUser}")
      ..writeln("📞 ${userData.phoneNumberOfUser}")
      ..writeln("📧 ${userData.emailOfUser}")
      ..writeln("📍 ${userData.addressOfUser}")
      ..writeln();
    for (var i = 0; i < cartData.productsList.length; i++) {
      final prod = cartData.productsList[i];
      final quantity = cartData.cartItemsList[i].quantity;
      buffer.writeln("• ${prod.nameProduct} × $quantity");
    }
    buffer.writeln();
    if (discountValue > 0) {
      buffer.writeln("🏷 Chegirma: $discountValue UZS");
    }
    buffer.writeln(
      "💰 Jami: ${cartData.totalCost - discountValue} UZS",
    );
    buffer.write(
      _receiptBytes != null ? "🧾 To'lov cheki ilova qilingan" : "🧾 Chek yo'q",
    );
    return buffer.toString();
  }

  Future<void> _placeOrder() async {
    if (_placingOrder) return;

    final userData = Provider.of<UserProvider>(context, listen: false);
    final cartData = Provider.of<CartProvider>(context, listen: false);

    if (_receiptBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("checkout_upload_required".tr())),
      );
      return;
    }

    setState(() => _placingOrder = true);

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      List productsList = cartData.productsList.asMap().entries.map((entry) {
        int i = entry.key;
        var prod = entry.value;
        return {
          "id": prod.idProduct,
          "name": prod.nameProduct,
          "image": prod.imageProduct,
          "single_price": prod.new_price_Product,
          "total_price":
              prod.new_price_Product * cartData.cartItemsList[i].quantity,
          "quantity": cartData.cartItemsList[i].quantity,
        };
      }).toList();

      Map<String, dynamic> orderData = {
        "user_id": currentUser!.uid,
        "created_at": DateTime.now().millisecondsSinceEpoch,
        "name": userData.nameOfUser,
        "email": userData.emailOfUser,
        "address": userData.addressOfUser,
        "phone": userData.phoneNumberOfUser,
        "discount": discountValue,
        "total": cartData.totalCost - discountValue,
        "productsList": productsList,
        "status": "WAITING_FOR_PAYMENT",
      };

      // 1) Buyurtmani saqlash. Bu bajarilmasa, savatcha ham tozalanmaydi.
      final orderRef = await orderViewModel.saveNewOrderInfo(data: orderData);

      // 2) Chekni admin panel uchun saqlash (bo'lmasa ham buyurtma qoladi)
      final receiptBase64 = base64Encode(_receiptBytes!);
      if (receiptBase64.length <= _maxReceiptBase64Length) {
        try {
          await orderViewModel.saveOrderReceipt(
            orderId: orderRef.id,
            imageBase64: receiptBase64,
          );
        } catch (e) {
          debugPrint("failed to save receipt: $e");
        }
      }

      // 3) Admin'ga Telegram: chek rasmi + tafsilotlar
      await telegramOrderService.sendOrder(
        text: _buildOrderMessage(
          orderId: orderRef.id,
          userData: userData,
          cartData: cartData,
        ),
        receiptBytes: _receiptBytes,
      );

      await cartViewModel.clearCart();

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, "/orders");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("checkout_success".tr())),
      );
    } catch (e) {
      debugPrint("failed to place order: $e");
      if (!mounted) return;
      setState(() => _placingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("checkout_error".tr())),
      );
    }
  }

  Widget _buildPaymentCard(PaymentSettingsModel payment) {
    final typeSuffix =
        payment.cardType.isEmpty ? "" : " (${payment.cardType})";
    final holderLine =
        payment.cardHolder.isEmpty ? "" : "\n${payment.cardHolder}";
    return Row(
      children: [
        Expanded(
          child: Text(
            "${"checkout_account".tr()}: ${payment.cardNumber}$typeSuffix$holderLine",
          ),
        ),
        IconButton(
          icon: const Icon(Icons.copy),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: payment.digitsOnly));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("checkout_account_copied".tr())),
            );
          },
        ),
      ],
    );
  }

  calculateDiscount(int discountPercentage, int totalCost) {
    discountValue = (discountPercentage * totalCost) ~/ 100;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFFDD5D79),
        title: Row(
          children: [
            const Icon(Icons.shopping_bag_outlined, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              "Checkout".tr(),
              style: const TextStyle(fontSize: 22, color: Colors.white),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Consumer<UserProvider>(
          builder: (context, userData, child) => Consumer<CartProvider>(
            builder: (context, cartData, child) {
              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // DELIVERY DETAILS CARD
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${"Name".tr()}: ${userData.nameOfUser}",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text("${"Email".tr()}: ${userData.emailOfUser}"),
                            SizedBox(height: 4),
                            Text("${"Phone".tr()}: ${userData.phoneNumberOfUser}"),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // BANK ACCOUNT CARD
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "checkout_bank_details".tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Karta raqami admin paneldan o'zgartiriladi
                            StreamBuilder(
                              stream: PaymentSettingsModel.doc.snapshots(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                        ConnectionState.waiting &&
                                    !snapshot.hasData) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: LinearProgressIndicator(
                                      color: Colors.pinkAccent,
                                    ),
                                  );
                                }
                                final payment = snapshot.hasData
                                    ? PaymentSettingsModel.fromJson(
                                        snapshot.data!.data(),
                                      )
                                    : PaymentSettingsModel.fallback;
                                return _buildPaymentCard(payment);
                              },
                            ),

                            Text("checkout_note".tr()),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // UPLOAD RECEIPT BUTTON
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _placingOrder ? null : pickReceipt,
                          icon: Icon(Icons.upload_file),
                          label: Text("checkout_choose_file".tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _receiptBytes != null
                              ? Text(
                                  "checkout_file_selected".tr(),
                                  style: TextStyle(color: Colors.green),
                                )
                              : Text("checkout_no_file".tr()),
                        ),
                      ],
                    ),
                    if (_receiptBytes != null) ...[
                      SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          _receiptBytes!,
                          height: 180,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                    SizedBox(height: 40),
                    Text(
                      "${"checkout_total".tr()}: ${cartData.totalCost - discountValue} UZS",
                      style: TextStyle(fontSize: 18),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      // Android 15+ (edge-to-edge): tugma tizim navigatsiya paneli ostiga kirmasin
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: _placingOrder ? null : _placeOrder,
              icon: _placingOrder
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Icon(Icons.lock_outline),
              label: Text(
                _placingOrder
                    ? "checkout_sending".tr()
                    : "checkout_place_order".tr(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.pinkAccent.shade100,
                disabledForegroundColor: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
