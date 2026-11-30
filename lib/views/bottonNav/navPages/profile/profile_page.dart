import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mumtozashop/providers/cart_provider.dart';
import 'package:mumtozashop/providers/user_provider.dart';
import 'package:mumtozashop/viewModel/auth_view_model.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Widget buildItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? Colors.pinkAccent),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget dividerWidget() {
    return const Divider(thickness: 0.8, indent: 16, endIndent: 16);
  }

  /// Akkauntni o'chirish: ogohlantirish + parolni tasdiqlash.
  Future<void> confirmAndDeleteAccount() async {
    final passwordController = TextEditingController();
    bool isDeleting = false;
    String? errorText;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text("Delete Account".tr()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("delete_account_warning".tr()),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                enabled: !isDeleting,
                decoration: InputDecoration(
                  labelText: "password".tr(),
                  errorText: errorText,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(dialogContext, false),
              child: Text("Cancel".tr()),
            ),
            TextButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      final password = passwordController.text.trim();
                      if (password.isEmpty) {
                        setDialogState(() => errorText = "Password cannot be empty.".tr());
                        return;
                      }
                      setDialogState(() {
                        isDeleting = true;
                        errorText = null;
                      });
                      final result = await AuthViewModel().deleteCurrentUserAccount(password: password);
                      if (!dialogContext.mounted) return;
                      if (result == "deleted") {
                        Navigator.pop(dialogContext, true);
                      } else {
                        setDialogState(() {
                          isDeleting = false;
                          errorText = result;
                        });
                      }
                    },
              child: isDeleting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text("Delete".tr(), style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );

    passwordController.dispose();

    if (deleted != true || !mounted) return;

    Provider.of<UserProvider>(context, listen: false).declineProvider();
    Provider.of<CartProvider>(context, listen: false).declineProvider();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Your account has been deleted.".tr())),
    );
    Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Profile",
          style: TextStyle(fontSize: 22, color: Colors.pinkAccent),
        ).tr(),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Consumer<UserProvider>(
              builder: (context, user, child) => Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.pink, Colors.pinkAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.nameOfUser,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            user.emailOfUser,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, "/edit_profile");
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            buildItem(
              icon: Icons.local_shipping_outlined,
              title: "Orders".tr(),
              onTap: () => Navigator.pushNamed(context, "/orders"),
            ),
            dividerWidget(),
            buildItem(
              icon: Icons.support_agent,
              title: "Support",
              onTap: () => Navigator.pushNamed(context, "/support"),
            ),
            dividerWidget(),

            buildItem(
              icon: Icons.policy_outlined,
              title: "Terms & Policy".tr(),
              onTap: () async {
                final Uri url = Uri.parse(
                  "https://sites.google.com/view/mumtozashop/home",
                );
                if (!await launchUrl(url, mode: LaunchMode.platformDefault)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Could not launch URL")),
                  );
                }
              },
            ),
            dividerWidget(),

            buildItem(
              icon: Icons.discount_outlined,
              title: "Discount & Offers".tr(),
              onTap: () => Navigator.pushNamed(context, "/coupons"),
            ),
            dividerWidget(),

            buildItem(
              icon: Icons.logout_outlined,
              title: "Logout".tr(),
              iconColor: Colors.grey,
              onTap: () async {
                Provider.of<UserProvider>(
                  context,
                  listen: false,
                ).declineProvider();
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  "/login",
                  (route) => true,
                );
              },
            ),
            dividerWidget(),

            buildItem(
              icon: Icons.delete_forever_outlined,
              title: "Delete Account".tr(),
              iconColor: Colors.red,
              onTap: confirmAndDeleteAccount,
            ),
          ],
        ),
      ),
    );
  }
}
