import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserViewModel {

  Stream<DocumentSnapshot> retrieveUserData() {
    if(FirebaseAuth.instance.currentUser == null) {
      return Stream.empty();
    }

    return FirebaseFirestore.instance.collection("users").doc(FirebaseAuth.instance.currentUser!.uid).snapshots();
  }

  updateUserData({required Map<String, dynamic> userData}) async {
    // set+merge: hujjat yo'q bo'lsa yaratadi, bor bo'lsa faqat shu maydonlarni yangilaydi
    await FirebaseFirestore.instance.collection("users").doc(FirebaseAuth.instance.currentUser!.uid).set(userData, SetOptions(merge: true));
  }

}