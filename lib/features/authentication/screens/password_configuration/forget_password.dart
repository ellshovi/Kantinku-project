import 'package:canteen/features/authentication/controllers/forget_password/forget_password_controller.dart';
import 'package:canteen/utils/constants/colors.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/constants/text_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final ForgetPasswordController forgetPasswordController = Get.put(ForgetPasswordController());
  TextEditingController userEmail = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
          padding: const EdgeInsets.all(TSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// headings
            Text(
                TTexts.forgetPasswordTitle,
                style: Theme.of(context).textTheme.headlineMedium
            ),
            const SizedBox(height: TSizes.spaceBtwItems),
            Text(
                TTexts.forgetPasswordSubTitle,
                style: Theme.of(context).textTheme.labelMedium
            ),
            const SizedBox(height: TSizes.spaceBtwSections * 2),

            /// text field
            TextFormField(
              decoration: const InputDecoration(
                labelText: TTexts.email,
                prefixIcon: Icon(Iconsax.direct_right),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: TSizes.spaceBtwSections),

            /// submit button
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () async {
                      String email = userEmail.text.trim();

                      if (email.isEmpty) {
                        Get.snackbar(
                          'Error', 'Mohon ketik emailmu untuk me-reset kata sandi.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: TColors.error.withOpacity(0.8),
                          colorText: TColors.white,
                        );
                      } else {
                        String email = userEmail.text.trim();
                        forgetPasswordController.forgetPassword(email);
                      }
                    },
                    child: const Text(TTexts.submit)
                )
            ),
          ],
        ),
      ),
    );
  }
}
