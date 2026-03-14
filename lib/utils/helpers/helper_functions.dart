import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class HelperFunctions {
  static void navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
    );
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    } else {
      return '${text.substring(0, maxLength)}...';
    }
  }

  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Size screenSize() {
    if (Get.context != null) {
      return MediaQuery.of(Get.context!).size;
    } else {
      const Text('Get.context is null. Returning default size.');
      return Size.zero;
    }
  }

  static double screenHeight() {
    if (Get.context != null) {
      return MediaQuery.of(Get.context!).size.height;
    } else {
      const Text('Get.context is null. Returning default height.');
      return 0;
    }
  }

  static double screenWidth() {
    if (Get.context != null) {
      return MediaQuery.of(Get.context!).size.width;
    } else {
      const Text('Get.context is null. Returning default width.');
      return 0;
    }
  }

  static String getFormattedDate(DateTime date, {String format = 'dd MMM yyyy'}) {
    return DateFormat(format).format(date);
  }

  static List<T> removeDuplicates<T>(List<T> list) {
    return list.toSet().toList();
  }

  static List<Widget> wrapWidgets(List<Widget> widgets, int rowSize) {
    final wrappedList = <Widget>[];
    for (var i = 0; i < widgets.length; i += rowSize) {
      final rowChildren = widgets.sublist(i, i + rowSize > widgets.length? widgets.length : i + rowSize);
      wrappedList.add(Row(children: rowChildren));
    }
    return wrappedList;
  }
}