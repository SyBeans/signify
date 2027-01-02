import 'package:flutter/widgets.dart';

class TourStep {
  final String id;
  final GlobalKey targetKey;

  /// Tab to activate before measuring (0=Home, 1=Emergency, 2=Translate, …).
  final int? targetTab;

  final String titleEn, titleFil;
  final String bodyEn, bodyFil;

  /// If true: user must tap the real target (transparent hole). No Next button.
  final bool interactive;

  /// If interactive: wait until the current tab equals this before advancing.
  final int? waitForTab;

  const TourStep({
    required this.id,
    required this.targetKey,
    this.targetTab,
    required this.titleEn,
    required this.titleFil,
    required this.bodyEn,
    required this.bodyFil,
    this.interactive = false,
    this.waitForTab,
  });
}
