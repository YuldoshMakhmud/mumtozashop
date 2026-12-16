import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderViewModel {
  Future<DocumentReference> saveNewOrderInfo({
    required Map<String, dynamic> data,
  }) {
    return FirebaseFirestore.instance.collection("orders").add(data);
  }

  /// To'lov cheki rasmi alohida hujjatda saqlanadi (buyurtmalar ro'yxati
  /// og'irlashmasin): order_receipts/{orderId}. Admin panelda ko'rinadi.
  Future<void> saveOrderReceipt({
    required String orderId,
    required String imageBase64,
  }) {
    return FirebaseFirestore.instance
        .collection("order_receipts")
        .doc(orderId)
        .set({
          "order_id": orderId,
          "user_id": FirebaseAuth.instance.currentUser!.uid,
          "created_at": DateTime.now().millisecondsSinceEpoch,
          "image": imageBase64,
        });
  }

  Stream<QuerySnapshot> fetchOrders() {
    return FirebaseFirestore.instance
        .collection("orders")
        .where("user_id", isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .orderBy("created_at", descending: true)
        .snapshots();
  }

  updateOrderStatus({
    required String docId,
    required Map<String, dynamic> orderData,
  }) async {
    await FirebaseFirestore.instance
        .collection("orders")
        .doc(docId)
        .update(orderData);
  }
}
