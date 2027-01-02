import 'package:flutter/widgets.dart';

/// GlobalKeys for every tour target. One shared instance per app run.
class TourKeys {
  // Home
  static final homeHero = GlobalKey();
  static final homeEmergency = GlobalKey();
  static final homePhrasebook = GlobalKey();
  static final homeHistory = GlobalKey();

  // Bottom nav
  static final bottomNavBar = GlobalKey();
  static final navItem0 = GlobalKey();
  static final navItem1 = GlobalKey();
  static final navItem2 = GlobalKey();
  static final navItem3 = GlobalKey();
  static final navItem4 = GlobalKey();

  // Translate
  static final translateCameraPreview = GlobalKey();
  static final translateHandChip = GlobalKey();
  static final translateFaceChip = GlobalKey();
  static final translatePredictionChips = GlobalKey();
  static final translateSentenceBuilder = GlobalKey();
  static final translateSpeakButton = GlobalKey();
  static final translateSaveButton = GlobalKey();
  static final translateClearButton = GlobalKey();
  static final translateBackspaceButton = GlobalKey();
  static final translateConfidenceBar = GlobalKey();

  // Emergency
  static final emergencySendCard = GlobalKey();
  static final emergencyShareButton = GlobalKey();
  static final emergencyNoteField = GlobalKey();
  static final emergencyGpsStatus = GlobalKey();
  static final emergencyContacts = GlobalKey();

  // Emergency Setup
  static final setupName = GlobalKey();
  static final setupAddContact = GlobalKey();
  static final setupGpsToggles = GlobalKey();

  // Settings — every control
  static final settingsEmergencySetup = GlobalKey();
  static final settingsDisplayLanguage = GlobalKey();
  static final settingsSpeechLanguage = GlobalKey();
  static final settingsShowEmotion = GlobalKey();
  static final settingsAutoSpeak = GlobalKey();
  static final settingsSpeechSpeed = GlobalKey();
  static final settingsDarkMode = GlobalKey();
  static final settingsTextSize = GlobalKey();
  static final settingsClearHistory = GlobalKey();
  static final settingsReplayTutorial = GlobalKey();
  static final settingsAbout = GlobalKey();

  // Phrasebook — first speak button on the list
  static final phrasebookSpeakButton = GlobalKey();
}
