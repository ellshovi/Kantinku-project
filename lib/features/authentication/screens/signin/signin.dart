import 'package:canteen/common/widgets/login_signup/form_divider.dart';
import 'package:canteen/common/widgets/login_signup/social_buttons.dart';
import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:canteen/features/authentication/controllers/signin/google_sign_in_controller.dart';
import 'package:canteen/features/authentication/controllers/signin/signin_controller.dart';
import 'package:canteen/features/authentication/controllers/user_data/get_user_data_controller.dart';
import 'package:canteen/features/kantin/pembeli/screens/pembeli_home.dart';
import 'package:canteen/features/kantin/penjual/screens/penjual_home.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/validators/validation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../common/widgets/loaders/loaders.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/text_strings.dart';
import '../password_configuration/forget_password.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.userType});

  final String userType;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final GoogleSignInController googleSignInController = Get.put(GoogleSignInController());
  final GetUserDataController getUserDataController = Get.put(GetUserDataController());
  final SignInController signInController = Get.put(SignInController());
  final AuthController authController = Get.put(AuthController());

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController userEmail = TextEditingController();
  TextEditingController userPassword = TextEditingController();

  bool _isChecked = false;

  @override
  void initState() {
    super.initState();
    /// SET userType dari parameter ke controller saat init
    authController.setUserType(widget.userType);
    signInController.setUserType(widget.userType);
    print("SignInScreen initialized with userType: ${widget.userType}");
  }

  @override
  void dispose() {
    userEmail.dispose();
    userPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// email
              TextFormField(
                controller: userEmail,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Iconsax.direct),
                  labelText: TTexts.email,
                  hintText: 'Email atau Username',
                ),
                autocorrect: false,
                keyboardType: TextInputType.text,
                textCapitalization: TextCapitalization.none,
                validator: (value) => Validator.validateEmptyText('Email atau Username', value),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              /// password
              Obx(() => TextFormField(
                controller: userPassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.password_check),
                  labelText: TTexts.password,
                  hintText: 'Kata sandi',
                  suffixIcon: IconButton(
                      onPressed: () {
                        signInController.isPasswordVisible.toggle();
                      },
                      icon: Icon(
                          signInController.isPasswordVisible.value ? Iconsax.eye : Iconsax.eye_slash
                      )
                  ),
                ),
                autocorrect: false,
                keyboardType: TextInputType.visiblePassword,
                textCapitalization: TextCapitalization.none,
                obscureText: !signInController.isPasswordVisible.value,
                validator: (value) => Validator.validatePasswordDetailed(value),
              )),
              const SizedBox(height: TSizes.spaceBtwItems),

              /// remember me & forget password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// remember me
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Checkbox(
                        value: _isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            _isChecked = value!;
                          });
                        },
                      ),
                      const Text(TTexts.rememberMe),
                    ],
                  ),
                  /// forget password
                  TextButton(
                      onPressed: () => Get.to(() => const ForgetPassword()),
                      child: const Text(TTexts.forgetPassword)
                  ),
                ],
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () async {
                      // ✅ Validasi form dulu
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }

                      String usrEmail = userEmail.text.trim();
                      String usrPassword = userPassword.text.trim();

                      // ✅ Tidak perlu cek lagi karena sudah ada validator
                      // Loading sudah dihandle di controller
                      UserCredential? userCredential = await signInController.signInMethod(usrEmail, usrPassword);

                      if (userCredential != null) {
                        // ✅ Cek email verification dulu
                        if (!userCredential.user!.emailVerified) {
                          Loaders.warning(
                            'Verifikasi email dulu ya 📧\nCek inbox atau folder spam',
                            duration: const Duration(seconds: 4),
                          );
                          return;
                        }

                        // ✅ Ambil data user
                        try {
                          var userData = await getUserDataController.getUserData(userCredential.user!.uid);

                          if (userData.isNotEmpty) {
                            bool isSeller = userData[0]['isSeller'] ?? false;

                            if (isSeller) {
                              Loaders.success('Semangat jualan! 💪');
                              Get.offAll(() => const SellerNavigationScreen());
                            } else {
                              Loaders.success('Selamat datang kembali! 🎉');
                              Get.offAll(() => const BuyerNavigationScreen());
                            }
                          } else {
                            Loaders.error('Data user tidak ditemukan');
                          }
                        } catch (e) {
                          print("Error getting user data: $e");
                          Loaders.error('Gagal memuat data user');
                        }
                      }
                      // Error message sudah dihandle di controller
                    },
                    child: Text(
                      TTexts.signIn,
                      style: Theme.of(context).textTheme.bodyMedium!.apply(
                          color: TColors.white,
                          fontWeightDelta: 2
                      ),
                    )
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// divider
              const FormDivider(dividerText: 'Atau'),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// social buttons
              SocialButtonGoogle(
                label: 'Sign In dengan Google',
                onPressed: () {
                  /// ✅ Pastikan userType sudah di-set sebelum Google Sign In
                  print("Google Sign In button pressed with userType: ${authController.userType.value}");
                  googleSignInController.signInWithGoogle();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}