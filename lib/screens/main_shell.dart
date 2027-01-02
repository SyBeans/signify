import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../tutorial/tour_controller.dart';
import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'emergency_screen.dart';
import 'translate_screen.dart';
import 'phrasebook_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tc = context.read<TourController>();
      tc.registerGoToTab(_goToTab);
      tc.setCurrentTab(_i);
    });
  }

  void _goToTab(int index) {
    if (index < 0 || index > 4) return;
    setState(() => _i = index);
    if (mounted) {
      context.read<TourController>().setCurrentTab(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onStartTranslation: () => _goToTab(2),
        onOpenEmergency: () => _goToTab(1),
        onOpenPhrasebook: () => _goToTab(3),
      ),
      const EmergencyScreen(),
      TranslateScreen(isActive: _i == 2),
      const PhrasebookScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _i, children: screens),
      bottomNavigationBar: SignifyBottomNav(current: _i, onTap: _goToTab),
    );
  }
}
