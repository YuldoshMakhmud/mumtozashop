import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:mumtozashop/viewModel/user_view_model.dart';

import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserViewModel userViewModel = UserViewModel();

  StreamSubscription<DocumentSnapshot>? userStreamSubscription;

  String nameOfUser = "";
  String emailOfUser = "";
  String addressOfUser = "";
  String phoneNumberOfUser = "";

  UserProvider() {
    getUserData();
  }

  getUserData() {
    userStreamSubscription?.cancel();

    userStreamSubscription = userViewModel.retrieveUserData().listen((
      dataSnapshot,
    ) {
      // Firestore'da profil hujjati yo'q bo'lsa (ro'yxatdan o'tishda yozilmay qolgan
      // yoki akkaunt o'chirilgan) — hech bo'lmasa Firebase Auth'dagi ma'lumotni ko'rsatamiz
      if (!dataSnapshot.exists || dataSnapshot.data() == null) {
        final authUser = FirebaseAuth.instance.currentUser;
        nameOfUser = authUser?.displayName ?? "";
        emailOfUser = authUser?.email ?? "";
        addressOfUser = "";
        phoneNumberOfUser = "";
        notifyListeners();
        return;
      }

      final UserModel userData = UserModel.fromJson(
        dataSnapshot.data() as Map<String, dynamic>,
      );
      nameOfUser = userData.name;
      emailOfUser = userData.email;
      addressOfUser = userData.address;
      phoneNumberOfUser = userData.phone;

      notifyListeners();
    });
  }

  declineProvider() {
    userStreamSubscription?.cancel();

    nameOfUser = "";
    emailOfUser = "";
    addressOfUser = "";
    phoneNumberOfUser = "";

    notifyListeners();
  }

  @override
  void dispose() {
    declineProvider();

    super.dispose();
  }
}
