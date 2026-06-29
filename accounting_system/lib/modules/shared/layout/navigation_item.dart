import 'package:flutter/material.dart';

class NavigationItem {
  final String title;
  final IconData icon;
  final String route;

  const NavigationItem({
    required this.title,
    required this.icon,
    required this.route,
  });
}

const List<NavigationItem> appNavigationItems = [
  NavigationItem(title: 'لوحة التحكم', icon: Icons.dashboard_outlined, route: '/'),
  NavigationItem(title: 'العملاء', icon: Icons.people_outline, route: '/customers'),
  NavigationItem(title: 'المعاملات', icon: Icons.receipt_long_outlined, route: '/transactions'),
  NavigationItem(title: 'التقارير', icon: Icons.bar_chart_outlined, route: '/reports'),
  NavigationItem(title: 'النسخ الاحتياطي', icon: Icons.cloud_sync_outlined, route: '/backup'),
  NavigationItem(title: 'سجلات النظام', icon: Icons.history_outlined, route: '/audit'),
  NavigationItem(title: 'الإعدادات', icon: Icons.settings_outlined, route: '/settings'),
];
