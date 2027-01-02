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

  Completer<void>? _phrasebookSpeakCompleter;

  // 🆕 Translate camera loading state — set by TranslateScreen when it
  //    starts/stops loading the camera. Overlay replaces tooltip buttons
  //    with spinners while this is true (and the step is on Translate).
  bool _translateCameraLoading = false;
  bool get translateCameraLoading => _translateCameraLoading;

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

  void notifyPhrasebookSpeak() {
    _phrasebookSpeakCompleter?.complete();
    _phrasebookSpeakCompleter = null;
  }

  /// 🆕 Called by TranslateScreen when the camera starts/stops loading.
  /// Only notifies if the value actually changed (avoids rebuild churn).
  void setTranslateCameraLoading(bool loading) {
    if (_translateCameraLoading != loading) {
      _translateCameraLoading = loading;
      notifyListeners();
    }
  }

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
    _phrasebookSpeakCompleter?.complete();
    _phrasebookSpeakCompleter = null;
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

    if (step.targetTab != null && step.targetTab != _currentTab) {
      _goToTab?.call(step.targetTab!);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    await WidgetsBinding.instance.endOfFrame;

    for (int scrollTry = 0; scrollTry < 3; scrollTry++) {
      final ctx = step.targetKey.currentContext;
      if (ctx != null) {
        try {
          await Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            alignment: 0.5,
            curve: Curves.easeOut,
          );
          await Future.delayed(const Duration(milliseconds: 150));
          break;
        } catch (_) {
          break;
        }
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }

    await WidgetsBinding.instance.endOfFrame;
    await Future.delayed(const Duration(milliseconds: 80));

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

    _pollTimer?.cancel();
    _pollTimer = null;

    if (step.interactive) {
      if (step.waitForTab != null) {
        _pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
          if (_currentTab == step.waitForTab) {
            _pollTimer?.cancel();
            _pollTimer = null;
            next();
          }
        });
      } else if (step.id == 'phrasebook_speak') {
        _phrasebookSpeakCompleter?.complete();
        _phrasebookSpeakCompleter = Completer<void>();
        _phrasebookSpeakCompleter!.future.then((_) => next());
      }
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _phrasebookSpeakCompleter?.complete();
    _phrasebookSpeakCompleter = null;
    super.dispose();
  }
}
