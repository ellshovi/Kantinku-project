import 'package:canteen/utils/constants/colors.dart';
import 'package:flutter/material.dart';

class DrinkCategory extends StatelessWidget {
  const DrinkCategory({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColors.primary,
        title: Text(
          'Daftar Minuman',
          style: Theme.of(context).textTheme.headlineSmall!.apply(color: TColors.white),
        ),
      ),
      body: const Center(
        child: Text('Minuman'),
      ),
    );
  }
}