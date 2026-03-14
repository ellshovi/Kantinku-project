import 'package:canteen/features/authentication/controllers/onboarding/onboarding_controller.dart';
import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:canteen/features/authentication/widgets/onboarding/onboarding_dot_navigation.dart';
import 'package:canteen/features/authentication/widgets/onboarding/onboarding_next_button.dart';
import 'package:canteen/utils/constants/image_strings.dart';
import 'package:canteen/utils/constants/sizes.dart';
import 'package:canteen/utils/constants/text_strings.dart';
import 'package:canteen/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnBoardingController());

    return Scaffold(
      body: Stack(
        children: [
          /// onboarding page 1 n 2
          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updatePageIndicator,
            children: [
              /// onboarding page 1
              const OnBoardingPageOne(
                  title: TTexts.onBoardingTitle1,
                  subtitleOne: TTexts.onBoardingSubTitle1,
                  subtitleTwo: TTexts.onBoardingSubTitle2,
                  image: TImages.onBoardingImage1),

              /// onboarding page 2
              OnBoardingPageTwo(
                controller: controller,
                title: TTexts.onBoardingTitle2,
                image: TImages.onBoardingImage2,
              ),
            ],
          ),

          /// dot navigation
          const OnBoardingDotNavigation(),

          /// next button
          OnBoardingNextButton(controller: controller),
        ],
      ),
    );
  }
}

class OnBoardingPageOne extends StatelessWidget {
  const OnBoardingPageOne({
    super.key,
    required this.image,
    required this.title,
    required this.subtitleOne,
    required this.subtitleTwo,
  });

  final String image, title, subtitleOne, subtitleTwo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
          Text(
            subtitleOne,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            subtitleTwo,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),
          Image(
            image: AssetImage(image),
            width: HelperFunctions.screenWidth() * 0.8,
            height: HelperFunctions.screenWidth() * 0.6,
          ),
          const SizedBox(height: TSizes.spaceBtwSections),
        ],
      ),
    );
  }
}

class OnBoardingPageTwo extends StatelessWidget {
  const OnBoardingPageTwo({
    super.key,
    required this.controller,
    required this.title,
    required this.image,
  });

  final String title, image;
  final OnBoardingController controller;

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find();

    return Padding(
      padding: const EdgeInsets.all(TSizes.defaultSpace),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
          Image(
            image: AssetImage(image),
            width: HelperFunctions.screenWidth() * 0.8,
            height: HelperFunctions.screenWidth() * 0.6,
          ),
          const SizedBox(height: TSizes.spaceBtwSections + 30),
          Text(
            TTexts.questionOpt,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: TSizes.spaceBtwItems),
          Obx(
            () => Wrap(
              spacing: 10.0,
              children: [
                Column(
                  children: [
                    ChoiceChip(
                      label: const Text(TTexts.penjualOpt),
                      selected: authController.userType.value == "Penjual",
                      onSelected: (bool selected) {
                        if (selected) {
                          authController.setUserType("Penjual");
                        }
                      },
                    ),
                    const SizedBox(height: TSizes.spaceBtwItems),
                    ChoiceChip(
                      label: const Text(TTexts.pembeliOpt),
                      selected: authController.userType.value == "Pembeli",
                      onSelected: (bool selected) {
                        if (selected) {
                          authController.setUserType("Pembeli");
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: TSizes.spaceBtwSections),
        ],
      ),
    );
  }
}