import 'package:flutter/material.dart';

import '../../../../utils/constants/colors.dart';
import '../curved_edges/curved_edges_widget.dart';
import 'circular_container.dart';

class PrimaryHeaderContainer extends StatelessWidget {
  const PrimaryHeaderContainer({
    super.key, required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CurvedEdgesWidget(
      child: Container(
          color: TColors.primary,
          padding: const EdgeInsets.all(0),
          child: SizedBox(
            height: 400,
            child: Stack(
              children: [
                Positioned(top: 100, right: -250, child: CircularContainer(backgroundColor: TColors.textWhite.withOpacity(0.1))),
                Positioned(bottom: -295, right: -80, child: CircularContainer(backgroundColor: TColors.textWhite.withOpacity(0.1))),
                Positioned(top: -350, left: -100, child: CircularContainer(backgroundColor: TColors.textWhite.withOpacity(0.1))),
                Positioned(top: -200, left: -350, child: CircularContainer(backgroundColor: TColors.textWhite.withOpacity(0.1))),
              ],
            ),
          )
      ),
    );
  }
}