import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../tutorial/tour_keys.dart';
import 'emergency_setup_screen.dart';
import 'about_screen.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    // 🆕 SingleChildScrollView + Column instead of ListView so every tour
    //    target stays in the widget tree — Scrollable.ensureVisible can
    //    reach tiles below the fold.
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Settings',
              style: AppText.header.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 24),
            _section('LANGUAGE'),
            _Segmented(
              key: TourKeys.settingsDisplayLanguage,
              options: const ['ENG', 'BOTH', 'FIL'],
              current: s.displayLanguage == 'eng'
                  ? 'ENG'
                  : s.displayLanguage == 'fil'
                  ? 'FIL'
                  : 'BOTH',
              onChanged: (v) {
                s.setDisplayLanguage(
                  v == 'ENG'
                      ? 'eng'
                      : v == 'FIL'
                      ? 'fil'
                      : 'both',
                );
              },
              title: 'Display language',
              subtitle: 'Text shown on screen',
            ),
            const SizedBox(height: 10),
            _Segmented(
              key: TourKeys.settingsSpeechLanguage,
              options: const ['ENG', 'FIL'],
              current: s.speechLanguage == 'fil' ? 'FIL' : 'ENG',
              onChanged: (v) => s.setSpeechLanguage(v == 'FIL' ? 'fil' : 'eng'),
              title: 'Speech language',
              subtitle: 'Voice used for output',
            ),
            // 🆕 Option B — informational hint when display ≠ speech.
            // Purely a note — no behavior change, just tells the user
            // the mismatch is intentional (not a bug).
            if (s.displayLanguage != 'both' &&
                s.speechLanguage != s.displayLanguage) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 14,
                      color: AppColors.textSoft,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.displayLanguage == 'eng'
                            ? 'Text in English · Voice in Filipino'
                            : 'Text in Filipino · Voice in English',
                        style: AppText.small,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            _section('EMERGENCY'),
            _NavTile(
              key: TourKeys.settingsEmergencySetup,
              title: 'Emergency Setup',
              subtitle: 'Name, contacts, and GPS for alerts',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmergencySetupScreen()),
              ),
            ),
            const SizedBox(height: 24),
            _section('TRANSLATION'),
            _SwitchTile(
              key: TourKeys.settingsShowEmotion,
              title: 'Show emotion',
              subtitle: 'Display 😊 emotion icons',
              value: s.showEmotion,
              onChanged: s.setShowEmotion,
            ),
            const SizedBox(height: 10),
            _SwitchTile(
              key: TourKeys.settingsAutoSpeak,
              title: 'Auto-speak',
              subtitle: 'Speak translations automatically',
              value: s.autoSpeak,
              onChanged: s.setAutoSpeak,
            ),
            const SizedBox(height: 10),
            _Segmented(
              key: TourKeys.settingsSpeechSpeed,
              options: const ['SLOW', 'NORMAL', 'FAST'],
              current: s.speechSpeed.toUpperCase(),
              onChanged: (v) => s.setSpeechSpeed(v.toLowerCase()),
              title: 'Speech speed',
            ),
            const SizedBox(height: 24),
            _section('APPEARANCE'),
            _SwitchTile(
              key: TourKeys.settingsDarkMode,
              title: 'Dark mode',
              value: s.darkMode,
              onChanged: s.setDarkMode,
            ),
            const SizedBox(height: 10),
            _Segmented(
              key: TourKeys.settingsTextSize,
              options: const ['S', 'M', 'L'],
              current: s.textSize,
              onChanged: s.setTextSize,
              title: 'Text size',
            ),
            const SizedBox(height: 24),
            _section('DATA'),
            _NavTile(
              key: TourKeys.settingsClearHistory,
              title: 'Clear history',
              onTap: () => _showClearHistoryDialog(context, s),
            ),
            const SizedBox(height: 10),
            _NavTile(
              key: TourKeys.settingsReplayTutorial,
              title: 'Replay tutorial',
              subtitle: 'How to use Signify',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const OnboardingScreen(replay: true),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _NavTile(
              key: TourKeys.settingsAbout,
              title: 'About Signify',
              subtitle: 'Version, models, and team',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context, AppState s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text(
          'This will permanently delete all your saved translations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              s.clearHistory();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('History cleared')));
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: AppText.label),
  );
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.white12 : AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.small),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  final List<String> options;
  final String current;
  final ValueChanged<String> onChanged;
  final String title;
  final String? subtitle;
  const _Segmented({
    super.key,
    required this.options,
    required this.current,
    required this.onChanged,
    required this.title,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.white12 : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: AppText.small),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isDark ? AppColors.navy : AppColors.bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: options.map((o) {
                final active = o == current;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(o),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? (isDark ? AppColors.navyLight : Colors.white)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        o,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? (isDark ? Colors.white : AppColors.textDark)
                              : AppColors.textSoft,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  const _NavTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? Colors.white12 : AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppText.small),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}
