import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../motion/premium_widgets.dart';
import 'dashboard_screen.dart';
import 'customers_screen.dart';
import 'service_records_screen.dart';
import 'recharge_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'new_service_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _tabs = const [
    DashboardScreen(),
    CustomersScreen(),
    ServiceRecordsScreen(),
    RechargeScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(child: _tabs[_tab]),
      floatingActionButton: _tab <= 2
          ? PressableScale(
              pressedScale: 0.9,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const NewServiceScreen(),
                settings: const RouteSettings(name: '/new-service'),
              )),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const FloatingActionButton(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  onPressed: null,
                  child: Icon(Icons.add_rounded, size: 26),
                ),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          border: Border(
            top: BorderSide(
              color: (isDark ? AppColors.darkBorder : AppColors.border).withOpacity(0.5),
              width: 0.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: 72,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, size: 22),
              selectedIcon: Icon(Icons.dashboard_rounded, size: 22, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline, size: 22),
              selectedIcon: Icon(Icons.people_rounded, size: 22, color: AppColors.primary),
              label: 'Customers',
            ),
            NavigationDestination(
              icon: Icon(Icons.handyman_outlined, size: 22),
              selectedIcon: Icon(Icons.handyman_rounded, size: 22, color: AppColors.primary),
              label: 'Repairs',
            ),
            NavigationDestination(
              icon: Icon(Icons.sim_card_outlined, size: 22),
              selectedIcon: Icon(Icons.sim_card_rounded, size: 22, color: AppColors.primary),
              label: 'Recharge',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined, size: 22),
              selectedIcon: Icon(Icons.analytics_rounded, size: 22, color: AppColors.primary),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, size: 22),
              selectedIcon: Icon(Icons.settings_rounded, size: 22, color: AppColors.primary),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
