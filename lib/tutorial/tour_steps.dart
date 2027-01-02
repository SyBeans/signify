import 'tour_keys.dart';
import 'tour_step.dart';

/// Basic first-launch tour (15 steps, ~10–12 minutes).
/// Runs AFTER the 7-card onboarding finishes.
/// Order: Home → Translate → Phrasebook → Emergency → Settings → Done.
final List<TourStep> basicTourSteps = [
  // 1 — interactive: Home → Translate
  TourStep(
    id: 'home_hero',
    targetKey: TourKeys.homeHero,
    targetTab: 0,
    interactive: true,
    waitForTab: 2,
    titleEn: 'Start here',
    titleFil: 'Magsimula rito',
    bodyEn: 'Tap "Start Translation" to open the live translator.',
    bodyFil: 'Pindutin ang "Start Translation" para buksan ang translator.',
  ),
  // 2 — camera preview
  TourStep(
    id: 'translate_preview',
    targetKey: TourKeys.translateCameraPreview,
    targetTab: 2,
    titleEn: 'Camera preview',
    titleFil: 'Camera preview',
    bodyEn:
        'Just sign in front of the camera — nothing to press. Your hand is detected automatically.',
    bodyFil:
        'Mag-sign lang sa harap ng camera — walang pipindutin. Kusang nakikita ang kamay mo.',
  ),
  // 3 — HAND chip
  TourStep(
    id: 'translate_hand_chip',
    targetKey: TourKeys.translateHandChip,
    targetTab: 2,
    titleEn: 'HAND indicator',
    titleFil: 'HAND indicator',
    bodyEn: 'Green = the camera sees your hand.',
    bodyFil: 'Berde = nakikita ng camera ang kamay mo.',
  ),
  // 4 — predictions
  TourStep(
    id: 'translate_predictions',
    targetKey: TourKeys.translatePredictionChips,
    targetTab: 2,
    titleEn: 'Top predictions',
    titleFil: 'Nangungunang predictions',
    bodyEn: "The model's top 3 guesses with confidence.",
    bodyFil: 'Nangungunang 3 hula ng modelo at kumpiyansa.',
  ),
  // 5 — sentence builder
  TourStep(
    id: 'translate_sentence',
    targetKey: TourKeys.translateSentenceBuilder,
    targetTab: 2,
    titleEn: 'Sentence builder',
    titleFil: 'Sentence builder',
    bodyEn:
        'Each sign you hold adds a word here. Hands down for 10 seconds saves it automatically.',
    bodyFil:
        'Bawat sign na ginagawa mo ay may idinadagdag na salita dito. Ibaba ang kamay ng 10 segundo para awtomatikong ma-save.',
  ),
  // 6 — Speak
  TourStep(
    id: 'translate_speak',
    targetKey: TourKeys.translateSpeakButton,
    targetTab: 2,
    titleEn: 'Speak the sentence',
    titleFil: 'Pakinggan ang pangungusap',
    bodyEn: 'Tap to hear the full sentence read aloud.',
    bodyFil: 'Pindutin para marinig ang buong pangungusap.',
  ),
  // 7 — Save
  TourStep(
    id: 'translate_save',
    targetKey: TourKeys.translateSaveButton,
    targetTab: 2,
    titleEn: 'Save now',
    titleFil: 'I-save ngayon',
    bodyEn: 'Save to History immediately — no need to wait for auto-save.',
    bodyFil:
        'I-save agad sa History — hindi na kailangang maghintay sa auto-save.',
  ),
  // 8 — interactive: Phrasebook tab
  TourStep(
    id: 'nav_phrasebook',
    targetKey: TourKeys.navItem3,
    targetTab: 2,
    interactive: true,
    waitForTab: 3,
    titleEn: 'Phrasebook tab',
    titleFil: 'Phrasebook tab',
    bodyEn: 'Tap to see ready-made phrases for common situations.',
    bodyFil:
        'Pindutin para makita ang mga handang parirala para sa karaniwang sitwasyon.',
  ),
  // 9 — interactive: tap a speak button on phrasebook
  TourStep(
    id: 'phrasebook_speak',
    targetKey: TourKeys.phrasebookSpeakButton,
    targetTab: 3,
    interactive: true,
    titleEn: 'Tap to speak',
    titleFil: 'Pindutin para magsalita',
    bodyEn: 'Tap any ▶ button to hear that phrase aloud.',
    bodyFil:
        'Pindutin ang kahit anong ▶ button para marinig ang pariralang iyon.',
  ),
  // 10 — interactive: Emergency tab
  TourStep(
    id: 'nav_emergency',
    targetKey: TourKeys.navItem1,
    targetTab: 3,
    interactive: true,
    waitForTab: 1,
    titleEn: 'Emergency tab',
    titleFil: 'Emergency tab',
    bodyEn: 'Tap to send an emergency alert to your contacts.',
    bodyFil: 'Pindutin para magpadala ng emergency alert sa mga contact mo.',
  ),
  // 11 — Send card
  TourStep(
    id: 'emergency_send',
    targetKey: TourKeys.emergencySendCard,
    targetTab: 1,
    titleEn: 'Send emergency alert',
    titleFil: 'Magpadala ng emergency alert',
    bodyEn:
        'One tap: SMS with your name, GPS location, and a note to your saved contacts.',
    bodyFil:
        'Isang pindot: SMS kasama ang pangalan, lokasyon, at note sa mga naka-save na contact.',
  ),
  // 12 — Share via app
  TourStep(
    id: 'emergency_share',
    targetKey: TourKeys.emergencyShareButton,
    targetTab: 1,
    titleEn: 'No load? Share via app',
    titleFil: 'Walang load? I-share via app',
    bodyEn:
        'If SMS fails or you have no load, send the same alert through Messenger, WhatsApp, or any app. Needs mobile data or Wi-Fi.',
    bodyFil:
        'Kung nabigo ang SMS o walang load, ipadala ang parehong alert sa Messenger, WhatsApp, o kahit anong app. Kailangan ng mobile data o Wi-Fi.',
  ),
  // 13 — interactive: Settings tab
  TourStep(
    id: 'nav_settings',
    targetKey: TourKeys.navItem4,
    targetTab: 1,
    interactive: true,
    waitForTab: 4,
    titleEn: 'Settings tab',
    titleFil: 'Settings tab',
    bodyEn:
        'Tap to open settings — language, emergency setup, dark mode, and more.',
    bodyFil:
        'Pindutin para buksan ang settings — language, emergency setup, dark mode, at iba pa.',
  ),
  // 14 — Emergency Setup tile
  TourStep(
    id: 'settings_emergency_setup',
    targetKey: TourKeys.settingsEmergencySetup,
    targetTab: 4,
    titleEn: 'Emergency Setup',
    titleFil: 'Emergency Setup',
    bodyEn:
        'Add your name (shown in the SMS), up to 3 emergency contacts, and GPS options for alerts.',
    bodyFil:
        'Idagdag ang pangalan (makikita sa SMS), hanggang 3 emergency contacts, at GPS options para sa alerts.',
  ),
  // 15 — Done
  TourStep(
    id: 'done',
    targetKey: TourKeys.bottomNavBar,
    targetTab: 4,
    titleEn: "You're ready!",
    titleFil: 'Handa ka na!',
    bodyEn:
        'Explore the other tabs. Replay this tour any time from Settings → Replay tutorial.',
    bodyFil:
        'Tuklasin ang ibang tabs. Ulitin ang tour na ito sa Settings → Replay tutorial.',
  ),
];
