import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CityMobileApp());
}

class CityMobileApp extends StatelessWidget {
  const CityMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider()..loadAll(),
      child: MaterialApp(
        title: 'City Mobile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: SplashScreen(child: const _Root()),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final needsSetup = p.shopSettings.ownerName.isEmpty && p.shopSettings.phoneNumber.isEmpty;
    return needsSetup ? const OnboardingScreen() : const HomeScreen();
  }
}
