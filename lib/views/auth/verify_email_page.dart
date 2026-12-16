import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';

/// Ro'yxatdan o'tgandan keyin (yoki emailni tasdiqlamagan hisob bilan kirganda)
/// ko'rsatiladi. Firebase yuborgan havola bosilmaguncha ilovaning ichiga
/// kirib bo'lmaydi, shuning uchun soxta email bilan hisob ochib bo'lmaydi.
///
/// Argument: {"send": true} — sahifa ochilishi bilan havolani yangidan yuboradi
/// (ro'yxatdan o'tishda havola allaqachon yuborilgan bo'ladi).
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  static const int _resendCooldownSeconds = 60;

  Timer? _checkTimer;
  Timer? _cooldownTimer;
  int _cooldown = 0;
  bool _sending = false;
  bool _checking = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
        return;
      }
      final args = ModalRoute.of(context)?.settings.arguments;
      final shouldSend = args is Map && args["send"] == true;
      if (shouldSend) {
        _sendLink();
      } else {
        // Ro'yxatdan o'tishda havola hozirgina yuborildi
        _startCooldown();
      }
    });

    // Foydalanuvchi pochtadagi havolani bosgach, ilova o'zi sezadi
    _checkTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _checkVerified(silent: true),
    );
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _cooldown--);
      if (_cooldown <= 0) timer.cancel();
    });
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendLink() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _sending) return;

    setState(() => _sending = true);
    try {
      await FirebaseAuth.instance.setLanguageCode(context.locale.languageCode);
      await user.sendEmailVerification();
      _showMessage("verify_sent".tr());
      _startCooldown();
    } on FirebaseAuthException catch (e) {
      if (e.code == "too-many-requests") {
        _showMessage("verify_too_many".tr());
        _startCooldown();
      } else {
        _showMessage(e.message ?? e.code);
      }
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _checkVerified({bool silent = false}) async {
    if (_checking || _done) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _checking = true;
    if (!silent && mounted) setState(() {});
    try {
      await user.reload();
      final refreshed = FirebaseAuth.instance.currentUser;
      if (refreshed != null && refreshed.emailVerified) {
        _done = true;
        _checkTimer?.cancel();
        _cooldownTimer?.cancel();
        // Yangi token: email_verified=true Firestore qoidalariga ham yetib borsin
        await refreshed.getIdToken(true);
        if (!mounted) return;
        Provider.of<UserProvider>(context, listen: false).getUserData();
        _showMessage("verify_success".tr());
        Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
        return;
      }
      if (!silent) _showMessage("verify_not_yet".tr());
    } catch (e) {
      if (!silent) _showMessage(e.toString());
    } finally {
      _checking = false;
      if (!silent && mounted) setState(() {});
    }
  }

  Future<void> _useAnotherAccount() async {
    _checkTimer?.cancel();
    _cooldownTimer?.cancel();
    Provider.of<UserProvider>(context, listen: false).declineProvider();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? "";

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Column(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.pink.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 48,
                    color: Colors.pinkAccent,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "verify_title".tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "verify_body".tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 8),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "verify_spam_hint".tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _checking ? null : () => _checkVerified(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: _checking
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "verify_check".tr(),
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: (_cooldown > 0 || _sending) ? null : _sendLink,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.pinkAccent,
                      side: const BorderSide(color: Colors.pinkAccent),
                    ),
                    child: Text(
                      _cooldown > 0
                          ? "verify_resend_in".tr(
                              namedArgs: {"seconds": _cooldown.toString()},
                            )
                          : "verify_resend".tr(),
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _useAnotherAccount,
                  child: Text(
                    "verify_other_account".tr(),
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
