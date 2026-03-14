import 'package:canteen/common/widgets/custom_shapes/curved_edges/curved_edges_home.dart';
import 'package:flutter/material.dart';

class CurvedEdgesHomeWidget extends StatelessWidget {
  const CurvedEdgesHomeWidget({
    super.key, this.child,
  });

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: CustomCurvedEdgesHome(),
      child: child,
    );
  }
}