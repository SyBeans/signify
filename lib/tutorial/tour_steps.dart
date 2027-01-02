import 'tour_keys.dart';
import 'tour_step.dart';

/// Basic first-launch tour (10 steps, ~2 minutes).
/// Runs AFTER the 7-card onboarding finishes.
final List<TourStep> basicTourSteps = [
  // 1 — interactive: tap "Start Translation" → switches to Translate tab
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
  // 4 — prediction chips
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
    bodyEn: 'Each sign you hold adds a word here.',
    bodyFil: 'Bawat sign na ginagawa mo ay may idinadagdag na salita dito.',
  ),
  // 6 — Speak button
  TourStep(
    id: 'translate_speak',
    targetKey: TourKeys.translateSpeakButton,
    targetTab: 2,
    titleEn: 'Speak the sentence',
    titleFil: 'Pakinggan ang pangungusap',
    bodyEn: 'Tap to hear the full sentence read aloud.',
    bodyFil: 'Pindutin para marinig ang buong pangungusap.',
  ),
  // 7 — Save button
  TourStep(
    id: 'translate_save',
    targetKey: TourKeys.translateSaveButton,
    targetTab: 2,
    titleEn: 'Save to History',
    titleFil: 'I-save sa History',
    bodyEn: 'Save this sentence so you can find it later.',
    bodyFil: 'I-save ang pangungusap para mahanap mo ulit.',
  ),
  // 8 — interactive: tap Emergency tab in bottom nav
  TourStep(
    id: 'nav_emergency',
    targetKey: TourKeys.navItem1,
    targetTab: 2,
    interactive: true,
    waitForTab: 1,
    titleEn: 'Emergency tab',
    titleFil: 'Emergency tab',
    bodyEn: 'Tap this tab to send an emergency alert to your contacts.',
    bodyFil:
        'Pindutin ito para magpadala ng emergency alert sa mga contact mo.',
  ),
  // 9 — Emergency send card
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
  // 10 — Done
  TourStep(
    id: 'done',
    targetKey: TourKeys.bottomNavBar,
    targetTab: 1,
    titleEn: "You're ready!",
    titleFil: 'Handa ka na!',
    bodyEn:
        'Explore the Phrasebook and History tabs. Replay this tour any time in Settings.',
    bodyFil:
        'Tuklasin ang Phrasebook at History tabs. Ulitin ang tour na ito sa Settings.',
  ),
];
