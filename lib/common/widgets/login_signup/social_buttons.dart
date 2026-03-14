import 'package:flutter/material.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/image_strings.dart';

class SocialButtonGoogle extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const SocialButtonGoogle({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        width: MediaQuery.of(context).size.width /1.12,
        height: MediaQuery.of(context).size.height / 16,
        decoration: BoxDecoration(
          color: Colors.blueGrey,
          borderRadius: BorderRadius.circular(10),
        ),
        child: TextButton.icon(
          icon: Image.asset(
            TImages.google,
            width: MediaQuery.of(context).size.width / 12,
            height: MediaQuery.of(context).size.width / 12,
          ),
          label: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.apply(color: TColors.white)),
          onPressed: onPressed,
        ),
      ),
    );
  }
}