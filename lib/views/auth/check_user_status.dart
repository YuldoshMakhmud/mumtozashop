import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CheckUserStatus extends StatefulWidget {
  const CheckUserStatus({super.key});

  @override
  State<CheckUserStatus> createState() => _CheckUserStatusState();
}

class _CheckUserStatusState extends State<CheckUserStatus> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((c) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Navigator.pushReplacementNamed(context, "/login");
      } else if (!user.emailVerified) {
        Navigator.pushReplacementNamed(context, "/verify_email");
      } else {
        Navigator.pushReplacementNamed(context, "/home");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator(color: Colors.pinkAccent)),
    );
  }
}
