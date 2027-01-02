import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import 'tour_controller.dart';
import 'tour_step.dart';

/// Mounted in MaterialApp.builder — shown only when a tour is active.
class TourOverlayHost extends StatelessWidget {
  const TourOverlayHost({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = context.watch<TourController>();
    if (!tc.isActive) return const SizedBox.shrink();
    return _TourOverlay(controller: tc);
  }
}

class _TourOverlay extends StatefulWidget {
  final TourController controller;
  const _TourOverlay({required this.controller});

  @override
  State<_TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<_TourOverlay>
    with SingleTickerProviderStateMixin {
  static const _highlight = AppColors.green;

  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = widget.controller;
    final step = tc.currentStep;
    final hole = tc.holeRect;
    final state = context.watch<AppState>();
    final lang = state.displayLanguage;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screen = MediaQuery.of(context).size;

    if (step == null) return const SizedBox.shrink();

    // Transition (tab switch / scroll / measure) — full "Loading…" state.
    // Wrapped in Material so the "Loading…" Text gets the theme style
    // (without this, Flutter shows a yellow double-underline in debug).
    if (hole == null || hole.isEmpty || tc.isTransitioning) {
      return Positioned.fill(
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(color: Colors.black54),
              ),
              IgnorePointer(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          color: _highlight,
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        lang == 'fil'
                            ? 'Naglo-load…'
                            : lang == 'eng'
                            ? 'Loading…'
                            : 'Loading… · Naglo-load…',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextButton(
                      onPressed: tc.skip,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white70,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Skip tour',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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

    // 4 barriers around the hole
    final barriers = <Widget>[
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: hole.top.clamp(0.0, screen.height),
        child: _barrier(),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: hole.bottom.clamp(0.0, screen.height),
        bottom: 0,
        child: _barrier(),
      ),
      Positioned(
        left: 0,
        top: hole.top,
        height: hole.height,
        width: hole.left.clamp(0.0, screen.width),
        child: _barrier(),
      ),
      Positioned(
        left: hole.right.clamp(0.0, screen.width),
        right: 0,
        top: hole.top,
        height: hole.height,
        child: _barrier(),
      ),
    ];

    if (!step.interactive) {
      barriers.add(
        Positioned.fromRect(
          rect: hole,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: Container(color: Colors.transparent),
          ),
        ),
      );
    }

    final pulseBorder = Positioned.fromRect(
      rect: hole,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (ctx, _) {
            final t = _pulseCtrl.value;
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _highlight.withOpacity(0.65 + 0.35 * t),
                  width: 3.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _highlight.withOpacity(0.35 * t),
                    blurRadius: 14 * t,
                    spreadRadius: 2 * t,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    final tooltip = _buildTooltip(
      context,
      tc,
      step,
      hole,
      screen,
      lang,
      isDark,
    );

    return Stack(children: [...barriers, pulseBorder, tooltip]);
  }

  Widget _barrier() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {},
    child: Container(color: Colors.black54),
  );

  Widget _buildTooltip(
    BuildContext context,
    TourController tc,
    TourStep step,
    Rect hole,
    Size screen,
    String lang,
    bool isDark,
  ) {
    final topSpace = hole.top;
    final bottomSpace = screen.height - hole.bottom;

    bool placeAbove = topSpace > bottomSpace;
    if (!placeAbove && bottomSpace < 250) placeAbove = true;
    if (placeAbove && topSpace < 250) placeAbove = false;

    const margin = 16.0;
    final tooltipWidth = (screen.width - margin * 2).clamp(220.0, 380.0);
    final left = (screen.width - tooltipWidth) / 2;

    final double top;
    if (placeAbove) {
      top = (hole.top - 20 - 260).clamp(20.0, screen.height - 260.0);
    } else {
      top = (hole.bottom + 20).clamp(20.0, screen.height - 260.0);
    }

    return Positioned(
      left: left,
      top: top,
      width: tooltipWidth,
      child: _tooltipCard(context, tc, step, isDark, lang),
    );
  }

  Widget _tooltipCard(
    BuildContext context,
    TourController tc,
    TourStep step,
    bool isDark,
    String lang,
  ) {
    final isInteractive = step.interactive;
    final isLast = tc.stepIndex == tc.totalSteps - 1;
    final stepNum = tc.stepIndex + 1;
    final total = tc.totalSteps;

    // 🆕 Translate camera loading → replace Skip + footer buttons with
    //    spinners (non-clickable) so the user doesn't accidentally advance
    //    steps while the camera is still initializing.
    final translateLoading = tc.translateCameraLoading && step.targetTab == 2;

    final cardBg = isDark ? AppColors.navyLight : AppColors.card;
    final titleColor = isDark ? Colors.white : AppColors.textDark;
    final bodyColor = isDark ? Colors.white70 : AppColors.textSoft;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _highlight.withOpacity(0.55), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header — progress badge + (Skip button OR spinner)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _highlight.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$stepNum / $total',
                      style: const TextStyle(
                        color: _highlight,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (translateLoading)
                    // 🆕 Spinner replaces Skip on Translate while loading
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: _highlight,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: tc.skip,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Title
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
              child: _titleText(lang, step, titleColor),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: _bodyText(lang, step, bodyColor),
            ),
            // Footer — (spinner) OR (tap hint) OR (Back + Next)
            if (translateLoading)
              // 🆕 Spinner replaces the whole footer on Translate while loading
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: _highlight,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              )
            else if (isInteractive)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _highlight.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.touch_app_rounded,
                        size: 16,
                        color: _highlight,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lang == 'fil'
                              ? 'Pindutin ang naka-highlight na button'
                              : lang == 'eng'
                              ? 'Tap the highlighted button'
                              : 'Tap the highlighted button · Pindutin ang naka-highlight na button',
                          style: const TextStyle(
                            color: _highlight,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                child: Row(
                  children: [
                    if (tc.stepIndex > 0)
                      TextButton(
                        onPressed: tc.previous,
                        child: Text(
                          lang == 'fil' ? 'Bumalik' : 'Back',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 60),
                    const Spacer(),
                    FilledButton(
                      onPressed: tc.next,
                      style: FilledButton.styleFrom(
                        backgroundColor: _highlight,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                      ),
                      child: Text(
                        isLast
                            ? (lang == 'fil' ? 'Tapusin' : 'Finish')
                            : (lang == 'fil' ? 'Susunod' : 'Next'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _titleText(String lang, TourStep step, Color color) {
    final main = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w800,
      color: color,
    );
    final sub = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color.withOpacity(0.7),
    );
    if (lang == 'eng') return Text(step.titleEn, style: main);
    if (lang == 'fil') return Text(step.titleFil, style: main);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step.titleEn, style: main),
        const SizedBox(height: 2),
        Text(step.titleFil, style: sub),
      ],
    );
  }

  Widget _bodyText(String lang, TourStep step, Color color) {
    final main = TextStyle(fontSize: 13, height: 1.4, color: color);
    if (lang == 'eng') return Text(step.bodyEn, style: main);
    if (lang == 'fil') return Text(step.bodyFil, style: main);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step.bodyEn, style: main),
        const SizedBox(height: 6),
        Text(
          step.bodyFil,
          style: main.copyWith(color: color.withOpacity(0.75)),
        ),
      ],
    );
  }
}
