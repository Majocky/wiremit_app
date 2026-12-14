import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../activity/activity_screen.dart';
import '../card/card_details_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';

/// Bottom navigation from the wireframe: Home, Cards, Activity, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(onSeeAllActivity: () => _select(2)),
          const CardDetailsScreen(asTab: true),
          const ActivityScreen(asTab: true),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _BottomNav(index: _index, onSelect: _select),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.credit_card_outlined, 'Cards'),
    (Icons.receipt_long_outlined, 'Activity'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.border))),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: '${_items[i].$2} tab, ${i + 1} of ${_items.length}',
                  onTap: () => onSelect(i),
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_items[i].$1, color: i == index ? c.primary : c.textSecondary),
                            const SizedBox(height: 2),
                            Text(
                              _items[i].$2,
                              textAlign: TextAlign.center,
                              style: WmText.caption.copyWith(
                                color: i == index ? c.textPrimary : c.textSecondary,
                                fontWeight: i == index ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
