import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'navigation_item.dart';

class Sidebar extends StatefulWidget {
  const Sidebar({super.key});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = _isCollapsed ? 80.0 : 250.0;
    final currentRoute = GoRouterState.of(context).uri.toString();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          left: Directionality.of(context) == TextDirection.rtl
              ? BorderSide(color: theme.dividerColor)
              : BorderSide.none,
          right: Directionality.of(context) == TextDirection.ltr
              ? BorderSide(color: theme.dividerColor)
              : BorderSide.none,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: _isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                if (!_isCollapsed)
                  Expanded(
                    child: Text(
                      'القائمة',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                IconButton(
                  icon: Icon(_isCollapsed ? Icons.menu : Icons.menu_open),
                  onPressed: () {
                    setState(() {
                      _isCollapsed = !_isCollapsed;
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: appNavigationItems.length,
              itemBuilder: (context, index) {
                final item = appNavigationItems[index];
                final isActive = currentRoute == item.route ||
                    (item.route != '/' && currentRoute.startsWith(item.route));

                return Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    leading: Icon(
                      item.icon,
                      color: isActive ? theme.colorScheme.primary : null,
                    ),
                    title: _isCollapsed
                        ? null
                        : Text(
                            item.title,
                            style: TextStyle(
                              color: isActive ? theme.colorScheme.primary : null,
                              fontWeight: isActive ? FontWeight.bold : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    selected: isActive,
                    selectedTileColor: theme.colorScheme.primaryContainer.withAlpha(77),
                    onTap: () {
                      context.go(item.route);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
