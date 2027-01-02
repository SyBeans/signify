import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../tutorial/tour_controller.dart';
import '../tutorial/tour_steps.dart';
import 'emergency_setup_screen.dart';

/// First-launch tutorial: 7 swipeable cards (English / Filipino / both,
/// following the Display language setting).
/// [replay] = true when opened from Settings (closing it just pops).
class OnboardingScreen extends StatefulWidget {
  final bool replay;
  const OnboardingScreen({super.key, this.replay = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _count = 7;
  final PageController _page = PageController();
  int _i = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _finish() {
    final tc = context.read<TourController>();
    final appState = context.read<AppState>();

    if (widget.replay) {
      // Replay mode: close the cards, then start the tour.
      Navigator.of(context).pop();
      Future.delayed(const Duration(milliseconds: 400), () {
        tc.start(basicTourSteps);
      });
      return;
    }

    // First-launch mode: set the flag → StartGate switches to MainShell
    // → wait for MainShell to build + register _goToTab, then start tour.
    appState.setOnboardingDone();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 250), () {
        tc.start(basicTourSteps);
      });
    });
  }

  void _next() {
    if (_i >= _count - 1) {
      _finish();
      return;
    }
    _page.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  void _openSetup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmergencySetupScreen()),
    );
  }

  // ── text helpers ──────────────────────────────────────────────
  String _l(String lang, String en, String fil) {
    if (lang == 'eng') return en;
    if (lang == 'fil') return fil;
    return '$en · $fil';
  }

  Widget _txt(String lang, String en, String fil, {bool title = false}) {
    final color = Theme.of(context).textTheme.bodyLarge?.color;
    final main = title
        ? TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)
        : TextStyle(fontSize: 15, height: 1.45, color: color);
    final second = title
        ? const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textSoft,
          )
        : const TextStyle(fontSize: 14, height: 1.4, color: AppColors.textSoft);

    if (lang == 'eng') {
      return Text(en, textAlign: TextAlign.center, style: main);
    }
    if (lang == 'fil') {
      return Text(fil, textAlign: TextAlign.center, style: main);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(en, textAlign: TextAlign.center, style: main),
        SizedBox(height: title ? 6 : 8),
        Text(fil, textAlign: TextAlign.center, style: second),
      ],
    );
  }

  Widget _pageBody(
    String lang,
    Widget art,
    String tEn,
    String tFil,
    String bEn,
    String bFil, {
    List<Widget> extra = const [],
  }) {
    return LayoutBuilder(
      builder: (context, c) {
        final minH = c.maxHeight > 24 ? c.maxHeight - 24 : 0.0;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minH),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                art,
                const SizedBox(height: 24),
                _txt(lang, tEn, tFil, title: true),
                const SizedBox(height: 12),
                _txt(lang, bEn, bFil),
                ...extra,
              ],
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _cardBox() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: isDark ? Colors.white12 : AppColors.border),
    );
  }

  // ── illustrations ─────────────────────────────────────────────
  Widget _miniBtn(IconData icon, Color color, Color bg) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 20),
  );

  Widget _signingArt() {
    return Container(
      width: 220,
      height: 190,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Center(
            child: SizedBox(
              width: 100,
              height: 125,
              child: CustomPaint(painter: _TutHandPainter()),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.green.withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '● HAND',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sentenceArt() {
    final color = Theme.of(context).textTheme.bodyLarge?.color;
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: _cardBox(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'GOOD MORNING',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Good morning.',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _miniBtn(Icons.arrow_back, AppColors.greyDark, AppColors.bg),
              _miniBtn(Icons.volume_up, Colors.white, AppColors.navy),
              _miniBtn(Icons.save_outlined, AppColors.blue, AppColors.blueSoft),
              _miniBtn(
                Icons.delete_outline_rounded,
                AppColors.red,
                AppColors.redSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emoCol(String emo, String mark, Color c) => Column(
    children: [
      Text(emo, style: const TextStyle(fontSize: 40)),
      const SizedBox(height: 6),
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          mark,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: c),
        ),
      ),
    ],
  );

  Widget _emotionArt() {
    return SizedBox(
      width: 280,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _emoCol('😲', '?', AppColors.orange),
              _emoCol('😢', '!', AppColors.red),
              _emoCol('😊', '.', AppColors.green),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.pan_tool_outlined, color: AppColors.grey),
              SizedBox(width: 8),
              Text(
                '10 s',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSoft,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: AppColors.grey, size: 18),
              SizedBox(width: 8),
              Icon(Icons.save_outlined, color: AppColors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emergencyArt() {
    return SizedBox(
      width: 270,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'SEND EMERGENCY ALERT',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.red),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.share_rounded, size: 16, color: AppColors.red),
                SizedBox(width: 6),
                Text(
                  'SHARE ALERT VIA APP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, String sub) {
    final color = Theme.of(context).textTheme.bodyLarge?.color;
    return Container(
      width: 270,
      padding: const EdgeInsets.all(14),
      decoration: _cardBox(),
      child: Row(
        children: [
          Icon(icon, color: AppColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(sub, style: AppText.small),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phraseArt() {
    return Column(
      children: [
        _tile(Icons.menu_book_rounded, 'Phrasebook', 'Tap ▶ to speak'),
        const SizedBox(height: 10),
        _tile(Icons.access_time_rounded, 'History', 'Your saved sentences'),
      ],
    );
  }

  Widget _doneArt() => Container(
    width: 110,
    height: 110,
    decoration: BoxDecoration(
      color: AppColors.green.withOpacity(0.15),
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.check_rounded, color: AppColors.green, size: 64),
  );

  Widget _welcomeArt() => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: Image.asset(
      'assets/icon/app_icon.png',
      width: 110,
      height: 110,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => Container(
        width: 110,
        height: 110,
        color: AppColors.navy,
        child: const Icon(
          Icons.sign_language_rounded,
          color: Colors.white,
          size: 56,
        ),
      ),
    ),
  );

  Widget _langPicker(AppState s) {
    Widget chip(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        selected: s.displayLanguage == value,
        onSelected: (_) => s.setDisplayLanguage(value),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          chip('ENG', 'eng'),
          chip('BOTH', 'both'),
          chip('FIL', 'fil'),
        ],
      ),
    );
  }

  Widget _emergencyButtons(String lang) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: _openSetup,
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: Text(_l(lang, 'Add now', 'Idagdag ngayon')),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: OutlinedButton(
              onPressed: _next,
              child: Text(_l(lang, 'Skip for now', 'Laktawan muna')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doneNotice(AppState s, String lang) {
    if (s.contacts.isNotEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.orange.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            _l(
              lang,
              'No emergency contacts yet.',
              'Wala pang emergency contact.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.orange,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
            ),
            onPressed: _openSetup,
            child: Text(_l(lang, 'Add now', 'Idagdag ngayon')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final lang = s.displayLanguage;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final last = _i == _count - 1;

    final pages = <Widget>[
      _pageBody(
        lang,
        _welcomeArt(),
        'Welcome to Signify',
        'Maligayang pagdating sa Signify',
        'Sign with your hands. The phone turns it into text and speech. No internet needed.',
        'Mag-sign gamit ang kamay. Gagawing teksto at boses ng telepono. Walang internet.',
        extra: [_langPicker(s)],
      ),
      _pageBody(
        lang,
        _signingArt(),
        'Sign in front of the camera',
        'Mag-sign sa harap ng camera',
        'Keep your hand in view, with good light, and not too far. Tap Allow when the phone asks for the camera.',
        'Ipakita ang kamay sa camera, may sapat na liwanag, at hindi malayo. Pindutin ang Allow kapag hiningi ang camera.',
      ),
      _pageBody(
        lang,
        _sentenceArt(),
        'Words build a sentence',
        'Bubuo ng pangungusap ang mga salita',
        'Each sign adds a word. Tap Speak to hear it, and Save to keep it.',
        'Bawat sign ay dagdag na salita. Pindutin ang Speak para marinig at Save para i-save.',
      ),
      _pageBody(
        lang,
        _emotionArt(),
        'Your face sets the ending',
        'Ang mukha mo ang magpapasya sa dulo',
        'Surprised = ?   Upset = !   Happy or calm = .\nHands down for 10 seconds saves the sentence.',
        'Gulat = ?   Malungkot o galit = !   Masaya o kalmado = .\nIbaba ang kamay ng 10 segundo para ma-save.',
      ),
      _pageBody(
        lang,
        _emergencyArt(),
        'Emergency alert',
        'Emergency alert',
        'One tap sends an SMS with your location to up to 3 people. SMS needs load. No load? Use Share via app (needs internet).',
        'Isang pindot, magpapadala ng SMS kasama ang lokasyon sa hanggang 3 tao. Kailangan ng load ang SMS. Walang load? Gamitin ang Share via app (kailangan ng internet).',
        extra: [_emergencyButtons(lang)],
      ),
      _pageBody(
        lang,
        _phraseArt(),
        'Phrasebook and History',
        'Phrasebook at History',
        'Phrasebook has ready phrases. History keeps your saved sentences.',
        'Ang Phrasebook ay may handang mga parirala. Ang History ay nag-iimbak ng mga na-save mong pangungusap.',
      ),
      _pageBody(
        lang,
        _doneArt(),
        "You're ready!",
        'Handa ka na!',
        'You can watch this again any time in Settings.',
        'Mapapanood mo ulit ito anumang oras sa Settings.',
        extra: [_doneNotice(s, lang)],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: last
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: _finish,
                        child: Text(_l(lang, 'Skip', 'Laktawan')),
                      ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                onPageChanged: (v) => setState(() => _i = v),
                children: pages,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_count, (k) {
                final active = k == _i;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? AppColors.blue : AppColors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? AppColors.blue : AppColors.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _next,
                  child: Text(
                    last
                        ? _l(lang, 'Start', 'Simulan')
                        : _l(lang, 'Next', 'Susunod'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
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

/// Small hand-skeleton drawing for the "signing" card.
class _TutHandPainter extends CustomPainter {
  static const List<List<double>> _points = [
    [0.50, 0.95],
    [0.28, 0.86],
    [0.14, 0.75],
    [0.06, 0.62],
    [0.02, 0.48],
    [0.38, 0.55],
    [0.34, 0.40],
    [0.31, 0.27],
    [0.28, 0.14],
    [0.53, 0.50],
    [0.53, 0.32],
    [0.53, 0.18],
    [0.53, 0.05],
    [0.68, 0.55],
    [0.71, 0.40],
    [0.73, 0.28],
    [0.76, 0.15],
    [0.80, 0.64],
    [0.86, 0.54],
    [0.90, 0.44],
    [0.94, 0.34],
  ];
  static const List<List<int>> _connections = [
    [0, 1],
    [0, 5],
    [0, 17],
    [5, 9],
    [9, 13],
    [13, 17],
    [1, 2],
    [2, 3],
    [3, 4],
    [5, 6],
    [6, 7],
    [7, 8],
    [9, 10],
    [10, 11],
    [11, 12],
    [13, 14],
    [14, 15],
    [15, 16],
    [17, 18],
    [18, 19],
    [19, 20],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pts = _points
        .map((p) => Offset(p[0] * size.width, p[1] * size.height))
        .toList(growable: false);
    final line = Paint()
      ..color = AppColors.green.withOpacity(0.7)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final c in _connections) {
      canvas.drawLine(pts[c[0]], pts[c[1]], line);
    }
    final dot = Paint()..color = AppColors.green;
    const tips = {0, 4, 8, 12, 16, 20};
    for (int i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], tips.contains(i) ? 4.0 : 2.6, dot);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
