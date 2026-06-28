import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const Radius xs = Radius.circular(4.0);
  static const Radius sm = Radius.circular(8.0);
  static const Radius md = Radius.circular(12.0);
  static const Radius lg = Radius.circular(16.0);
  static const Radius xl = Radius.circular(24.0);
  
  static const BorderRadius borderXs = BorderRadius.all(xs);
  static const BorderRadius borderSm = BorderRadius.all(sm);
  static const BorderRadius borderMd = BorderRadius.all(md);
  static const BorderRadius borderLg = BorderRadius.all(lg);
  static const BorderRadius borderXl = BorderRadius.all(xl);
}
