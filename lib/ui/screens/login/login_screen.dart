
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c17/l10n/app_localizations.dart';
import 'package:evently_c17/ui/model/user_dm.dart';
import 'package:evently_c17/ui/utils/app_assets.dart';
import 'package:evently_c17/ui/utils/app_colors.dart';
import 'package:evently_c17/ui/utils/app_dialogs.dart';
import 'package:evently_c17/ui/utils/app_routes.dart';
import 'package:evently_c17/ui/utils/app_styles.dart';
import 'package:evently_c17/ui/widgets/app_textfield.dart';
import 'package:evently_c17/ui/widgets/evently_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<UserDM?> _getUserDirectly(String uid) async {
    var doc = await FirebaseFirestore.instance.collection("Users").doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserDM.fromJson(doc.data()!);
    }
    return null;
  }

  Future<void> _saveUserDirectly(UserDM user) async {
    await FirebaseFirestore.instance.collection("Users").doc(user.id).set(user.toJson());
  }

  @override
  Widget build(BuildContext context) {
    var localization = AppLocalizations.of(context)!;
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.offWhite,
        body: Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Image.asset(AppAssets.appLogo, height: 120),
                const SizedBox(height: 48),
                Text(localization.loginHeaderMessage, style: AppTextStyles.blue24SemiBold),
                const SizedBox(height: 24),
                AppTextField(hint: localization.emailHint, controller: emailController, prefixIcon: SvgPicture.asset(AppAssets.icEmailSvg)),
                const SizedBox(height: 16),
                AppTextField(hint: localization.passwordHint, isPassword: true, controller: passwordController, prefixIcon: SvgPicture.asset(AppAssets.icLockSvg)),
                const SizedBox(height: 32),
                buildLoginButton(),
                const SizedBox(height: 24),
                EventlyButton(
                  text: localization.googleLogin,
                  onPress: () async {
                    try {
                      showLoading(context);
                      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
                      if (googleUser == null) { if (mounted) Navigator.pop(context); return; }
                      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
                      final credential = GoogleAuthProvider.credential(accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
                      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
                      UserDM? user = await _getUserDirectly(userCredential.user!.uid);
                      if (user == null) {
                        user = UserDM(id: userCredential.user!.uid, name: userCredential.user!.displayName ?? "User", email: userCredential.user!.email ?? "", address: '', phoneNumber: '');
                        await _saveUserDirectly(user);
                      }
                      UserDM.currentUser = user;
                      if (!mounted) return;
                      Navigator.pop(context);

                      Navigator.pushReplacement(context, AppRoutes.navigation);
                    } catch (e) {
                      if (mounted) Navigator.pop(context);
                      showMessage(context, e.toString(), title: "Error", posText: "ok");
                    }
                  },
                  backgroundColor: AppColors.white,
                  textStyle: AppTextStyles.blue18Medium,
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLoginButton() => EventlyButton(
    text: AppLocalizations.of(context)!.login,
    onPress: () async {
      try {
        showLoading(context);
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailController.text.trim(), password: passwordController.text);
        UserDM? user = await _getUserDirectly(credential.user!.uid);
        if (user != null) {
          UserDM.currentUser = user;
          if (!mounted) return;
          Navigator.pop(context);

          Navigator.pushReplacement(context, AppRoutes.navigation);
        } else {
          throw Exception("User not found");
        }
      } catch (e) {
        if (!mounted) return;
        Navigator.pop(context);
        showMessage(context, e.toString(), title: "Error", posText: "ok");
      }
    },
  );
}