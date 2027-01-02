import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'tour_step.dart';

class TourController extends ChangeNotifier {
  List<TourStep> _steps = [];
  int _stepIndex = -1;
  Rect? _holeRect;
  bool _isActive = false;
  bool _isTransitioning = false;

  int _currentTab = 0;
  void Function(int)? _goToTab;
  Timer? _pollTimer;

  bool get isActive => _isActive;
  int get stepIndex => _stepIndex;
  int get totalSteps => _steps.length;
  TourStep? get currentStep => (_stepIndex >= 0 && _stepIndex < _steps.length)
      ? _steps[_stepIndex]
      : null;
  Rect? get holeRect => _holeRect;
  bool get isTransitioning => _isTransitioning;
  int get currentTab => _currentTab;

  void registerGoToTab(void Function(int) fn) => _goToTab = fn;

  void setCurrentTab(int tab) {
    _currentTab = tab;
    notifyListeners();
  }

  /// Start a tour. Retries briefly if MainShell hasn't registered `_goToTab` yet.
  void start(List<TourStep> steps) {
    if (steps.isEmpty) return;
    if (_goToTab == null) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (_goToTab != null) {
          start(steps);
        } else {
          debugPrint('⚠️ Tour: no tab callback — cannot start');
        }
      });
      return;
    }
    _steps = steps;
    _isActive = true;
    _stepIndex = 0;
    _holeRect = null;
    notifyListeners();
    _activateStep(0);
  }

  void skip() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _isActive = false;
    _stepIndex = -1;
    _holeRect = null;
    _isTransitioning = false;
    _goToTab?.call(0);
    notifyListeners();
  }

  void next() {
    if (_stepIndex + 1 >= _steps.length) {
      skip();
      return;
    }
    _stepIndex++;
    _holeRect = null;
    notifyListeners();
    _activateStep(_stepIndex);
  }

  void previous() {
    if (_stepIndex <= 0) return;
    _stepIndex--;
    _holeRect = null;
    notifyListeners();
    _activateStep(_stepIndex);
  }

  Future<void> _activateStep(int i) async {
    if (i < 0 || i >= _steps.length) return;
    final step = _steps[i];
    _isTransitioning = true;
    notifyListeners();

    // Switch tab if needed
    if (step.targetTab != null && step.targetTab != _currentTab) {
      _goToTab?.call(step.targetTab!);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // Wait a frame for layout
    await WidgetsBinding.instance.endOfFrame;
    await Future.delayed(const Duration(milliseconds: 80));

    // Measure with retries
    Rect? rect;
    for (int attempt = 0; attempt < 10; attempt++) {
      final box =
          step.targetKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final topLeft = box.localToGlobal(Offset.zero);
        rect = Rect.fromLTWH(
          topLeft.dx,
          topLeft.dy,
          box.size.width,
          box.size.height,
        );
        break;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (rect == null) {
      debugPrint('⚠️ Tour: target not found (${step.id}) — skipping');
      _isTransitioning = false;
      notifyListeners();
      if (_stepIndex + 1 < _steps.length) {
        next();
      } else {
        skip();
      }
      return;
    }

    _holeRect = rect;
    _isTransitioning = false;
    notifyListeners();

    // Poll for tab change on interactive steps
    _pollTimer?.cancel();
    if (step.interactive && step.waitForTab != null) {
      _pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (_currentTab == step.waitForTab) {
          _pollTimer?.cancel();
          _pollTimer = null;
          next();
        }
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
