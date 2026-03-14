import 'package:canteen/common/widgets/loaders/loaders.dart';
import 'package:canteen/features/authentication/controllers/signup/signup_controller.dart';
import 'package:canteen/features/authentication/screens/verify_email/verify_email.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/validators/validation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/text_strings.dart';
import '../../controllers/signin/auth_controller.dart';

class SignUpScreen extends StatefulWidget {
  final String userType;

  const SignUpScreen({super.key, required this.userType});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final SignUpController signUpController = Get.put(SignUpController());
  final AuthController authController = Get.put(AuthController());

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TextEditingController userEmail = TextEditingController();
  TextEditingController userName = TextEditingController();
  TextEditingController userPassword = TextEditingController();
  TextEditingController userConfirmPassword = TextEditingController();
  TextEditingController userPhoneNumber = TextEditingController();
  TextEditingController userShopName = TextEditingController();

  @override
  void initState() {
    super.initState();
    signUpController.setUserType(widget.userType);
    print("SignUpScreen initialized with userType: ${widget.userType}");
  }

  @override
  void dispose() {
    userEmail.dispose();
    userName.dispose();
    userPassword.dispose();
    userConfirmPassword.dispose();
    userPhoneNumber.dispose();
    userShopName.dispose();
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
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              /// username
              TextFormField(
                controller: userName,
                decoration: const InputDecoration(
                  labelText: TTexts.username,
                  prefixIcon: Icon(Iconsax.user_edit),
                  hintText: 'Username',
                ),
                keyboardType: TextInputType.text,
                validator: (value) => Validator.validateEmptyText('Username', value),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              /// shop name - hanya untuk penjual
              Obx(() => Visibility(
                visible: signUpController.userType.value == 'Penjual',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: userShopName,
                      decoration: const InputDecoration(
                        labelText: TTexts.shopName,
                        prefixIcon: Icon(Iconsax.shop),
                        hintText: 'Nama stan',
                      ),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (signUpController.userType.value == 'Penjual') {
                          return Validator.validateEmptyText('Nama stan', value);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: TSizes.spaceBtwInputFields),
                  ],
                ),
              )),

              /// email
              TextFormField(
                controller: userEmail,
                decoration: const InputDecoration(
                  labelText: TTexts.email,
                  prefixIcon: Icon(Iconsax.direct),
                  hintText: 'E-mail',
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => Validator.validateEmail(value),
              ),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              /// password
              Obx(() => TextFormField(
                controller: userPassword,
                decoration: InputDecoration(
                  labelText: TTexts.password,
                  prefixIcon: const Icon(Iconsax.password_check),
                  suffixIcon: IconButton(
                      onPressed: () {
                        signUpController.isPasswordVisible.toggle();
                      },
                      icon: Icon(
                          signUpController.isPasswordVisible.value ? Iconsax.eye : Iconsax.eye_slash
                      )
                  ),
                  hintText: 'Kata sandi',
                ),
                obscureText: !signUpController.isPasswordVisible.value,
                keyboardType: TextInputType.visiblePassword,
                validator: (value) => Validator.validatePasswordDetailed(value),
              )),
              const SizedBox(height: TSizes.spaceBtwInputFields),

              /// confirm password
              Obx(() => TextFormField(
                controller: userConfirmPassword,
                decoration: InputDecoration(
                  labelText: TTexts.confirmPassword,
                  prefixIcon: const Icon(Iconsax.password_check),
                  suffixIcon: IconButton(
                      onPressed: () {
                        signUpController.isPasswordVisible.toggle();
                      },
                      icon: Icon(
                          signUpController.isPasswordVisible.value ? Iconsax.eye : Iconsax.eye_slash
                      )
                  ),
                  hintText: 'Konfirmasi kata sandi',
                ),
                obscureText: !signUpController.isPasswordVisible.value,
                keyboardType: TextInputType.visiblePassword,
                validator: (value) {
                  if (value != userPassword.text) {
                    return 'Kata sandi tidak cocok';
                  }
                  return Validator.validatePasswordDetailed(value);
                },
              )),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    /// ✅ Validasi form terlebih dahulu
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    String username = userName.text.trim();
                    String email = userEmail.text.trim();
                    String phoneNumber = userPhoneNumber.text.trim();
                    String password = userPassword.text.trim();
                    String confirmPassword = userConfirmPassword.text.trim();
                    String userDeviceToken = '';

                    String? shopName;
                    if (signUpController.userType.value == 'Penjual') {
                      shopName = userShopName.text.trim();
                    }

                    print("Attempting signup with:");
                    print("Username: $username");
                    print("Email: $email");
                    print("UserType: ${signUpController.userType.value}");

                    // ✅ Loading sudah ada di controller, tidak perlu di sini
                    UserCredential? userCredential = await signUpController.signUpWithEmailAndPassword(
                        username,
                        shopName,
                        email,
                        phoneNumber,
                        password,
                        confirmPassword,
                        userDeviceToken
                    );

                    if (userCredential != null) {
                      // ✅ Success message sudah ada di controller, tapi kita bisa override di sini
                      Loaders.success(
                        'Cek emailmu untuk verifikasi ya!',
                        duration: const Duration(seconds: 4),
                      );

                      /// Sign out user agar harus login kembali setelah verifikasi
                      await FirebaseAuth.instance.signOut();

                      /// Kembali ke auth screen
                      Get.offAll(() => VerifyEmailScreen(userType: widget.userType, email: email));
                    }
                  },
                  child: Text(
                    TTexts.signUp,
                    style: Theme.of(context).textTheme.bodyMedium!.apply(
                        color: TColors.white,
                        fontWeightDelta: 2
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}