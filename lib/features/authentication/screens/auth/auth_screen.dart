import 'package:canteen/features/authentication/screens/onboarding/onboarding.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/device/device_utility.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/colors.dart';
import '../../controllers/signin/auth_controller.dart';
import '../signin/signin.dart';
import '../signup/signup.dart';

class AuthScreen extends StatelessWidget{
  final AuthController authController = Get.put(AuthController());
  final String userType;

  AuthScreen({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final dark = HelperFunctions.isDarkMode(context);

    return WillPopScope(
      onWillPop: () async {
        Get.off(() => const OnBoardingScreen());
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
        ),
        body: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// content
              Expanded(
                child: Obx(
                      () {
                        return authController.selectedSegment.value == 0
                            ? SignInScreen(userType: userType)
                            : SignUpScreen(userType: userType);
                        },
                ),
              ),

              /// notes for that user can only use one account for each options.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: TColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: TColors.primary.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lightbulb,
                      size: 20,
                      color: Color.fromRGBO(238, 181, 55, 1.0),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Satu email hanya bisa untuk satu peran ya',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: TColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),

              /// sliding segmented control
              Padding(
                padding: EdgeInsets.only(
                  bottom: DeviceUtils.getBottomNavigationBarHeight(),
                  left: 20,
                  right: 20,
                ),
                child: Obx(
                      () => CupertinoSlidingSegmentedControl(
                        backgroundColor: dark ? TColors.darkerGrey : TColors.grey,
                        thumbColor: dark ? TColors.primary : TColors.primary,
                        groupValue: authController.selectedSegment.value,
                        children: const {
                          0: Padding(
                            padding: EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
                            child: Text(
                              'Sign In',
                              textAlign: TextAlign.justify,
                            ),
                          ),
                          1: Padding(
                            padding: EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
                            child: Text(
                                'Sign Up',
                                textAlign: TextAlign.justify,
                            ),
                          )
                        },
                        onValueChanged: (int? newValue) {
                          authController.setSelectedSegment(newValue ?? 0);
                          },
                      ),
                ),
              ),
            ],
        ),
      ),
    );
  }
}