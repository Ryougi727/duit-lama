// lib/common/animations/nav.dart
import 'package:flutter/material.dart';
import 'page_transition.dart';

class Nav {
  static push(BuildContext context, Widget page) {
    Navigator.push(context, PageTransition.to(page));
  }

  static replace(BuildContext context, Widget page) {
    Navigator.pushReplacement(context, PageTransition.to(page));
  }
}
