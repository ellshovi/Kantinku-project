import 'package:flutter/material.dart';

class CustomCurvedEdgesHome extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height);

    // Adjust these values to move the curve lower
    final curveHeight = size.height - 5; // Increased from size.height - 20
    const curveWidth = 40.0; // Increased from 30

    final firstCurve = Offset(0, curveHeight);
    final lastCurve = Offset(curveWidth, curveHeight);
    path.quadraticBezierTo(firstCurve.dx, firstCurve.dy, lastCurve.dx, lastCurve.dy);

    final secondFirstCurve = Offset(size.width / 2, size.height);
    final secondLastCurve = Offset(size.width - curveWidth, curveHeight);
    path.quadraticBezierTo(secondFirstCurve.dx, secondFirstCurve.dy, secondLastCurve.dx, secondLastCurve.dy);

    final thirdFirstCurve = Offset(size.width, curveHeight);
    final thirdLastCurve = Offset(size.width, size.height);
    path.quadraticBezierTo(thirdFirstCurve.dx, thirdFirstCurve.dy, thirdLastCurve.dx, thirdLastCurve.dy);

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}