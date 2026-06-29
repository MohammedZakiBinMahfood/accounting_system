import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../auth/provider/auth_provider.dart';
import '../../../../app/theme.dart';

class TopBar extends ConsumerWidget implements PreferredSizeWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.business),
          const SizedBox(width: 8),
          Text(
            AppConstants.appName,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(ref.watch(themeModeProvider) == ThemeMode.light ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
          onPressed: () {
            final currentMode = ref.read(themeModeProvider);
            ref.read(themeModeProvider.notifier).state = currentMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
          },
          tooltip: 'تغيير المظهر',
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
          tooltip: 'الإشعارات',
        ),
        const SizedBox(width: 8),
        PopupMenuButton(
          icon: const CircleAvatar(
            child: Icon(Icons.person),
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              onTap: () {
                ref.read(authRepositoryProvider).logout();
              },
              child: const Row(
                children: [
                  Icon(Icons.logout),
                  SizedBox(width: 8),
                  Text('تسجيل الخروج'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
