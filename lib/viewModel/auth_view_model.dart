import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class AuthViewModel {

  createUserAccountWithEmailAndPassword(String name, String userEmail, String userPassword) async {
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: userEmail, password: userPassword);

      await storeUserData(name: name, userEmail: userEmail);

      // Email haqiqatan foydalanuvchiniki ekanini tekshirish: Firebase tasdiqlash
      // havolasini yuboradi. Tasdiqlanmaguncha ilova VerifyEmailPage'da qoladi.
      try {
        await credential.user?.sendEmailVerification();
      } catch (ecp) {
        // Yuborilmasa ham hisob yaratilgan: VerifyEmailPage'da qayta yuborish mumkin
        print("failed to send verification email: $ecp");
      }

      return "SignUp Successful";
    } on FirebaseAuthException catch (ecp) {
      return ecp.message.toString();
    }
  }

  storeUserData({required String name, required String userEmail}) async {
    try {
      Map<String, dynamic> userData = {
        "name": name,
        "email": userEmail,
      };
      await FirebaseFirestore.instance
          .collection("users")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .set(userData);
    } catch (ecp) {
      print("failed to save user data: $ecp");
    }
  }

  loginWithEmailAndPassword(String userEmail, String userPassword, BuildContext context) async {
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: userEmail,
          password: userPassword
      );

      // Emailni tasdiqlamagan (masalan, soxta email bilan ochilgan) hisob
      // ilovaga kirmaydi: avval tasdiqlash sahifasiga yo'naltiriladi
      if (credential.user != null && !credential.user!.emailVerified) {
        return "Email Not Verified";
      }

      Provider.of<UserProvider>(context, listen: false).getUserData();

      return "Login Successful";
    } on FirebaseAuthException catch (ecp) {
      return ecp.message.toString();
    }
  }

  /// Joriy foydalanuvchining akkauntini va shaxsiy ma'lumotlarini o'chiradi
  /// (Google Play "Account deletion" talabi).
  ///
  /// Avval parol bilan qayta tasdiqlanadi, shunda Firestore ma'lumotlari
  /// o'chib, Auth akkaunti qolib ketadigan holat bo'lmaydi.
  ///
  /// Natija: "deleted" — muvaffaqiyatli, boshqa matn — xatolik xabari.
  Future<String> deleteCurrentUserAccount({required String password}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return "No signed-in user";

    try {
      final credential = EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);

      final userDoc = FirebaseFirestore.instance.collection("users").doc(user.uid);

      // Savatchadagi mahsulotlarni o'chirish (subcollection avtomatik o'chmaydi)
      final cartItems = await userDoc.collection("cart").get();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in cartItems.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(userDoc);
      await batch.commit();

      // Firebase Auth akkauntini o'chirish
      await user.delete();
      return "deleted";
    } on FirebaseAuthException catch (ecp) {
      return ecp.message ?? ecp.code;
    } catch (ecp) {
      return ecp.toString();
    }
  }

}