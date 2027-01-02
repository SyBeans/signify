import 'tour_keys.dart';
import 'tour_step.dart';

/// First-launch tour (34 steps, ~12–16 minutes).
/// Runs AFTER the 7-card onboarding finishes.
/// Order: Home → Translate → Phrasebook → Emergency → Emergency Setup → Settings → Done.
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
  // 4 — FACE chip
  TourStep(
    id: 'translate_face_chip',
    targetKey: TourKeys.translateFaceChip,
    targetTab: 2,
    titleEn: 'FACE indicator',
    titleFil: 'FACE indicator',
    bodyEn:
        'Green = face is detected. This is used for emotion — your face sets the sentence punctuation.',
    bodyFil:
        'Berde = nakikita ang mukha mo. Ito ang ginagamit para sa emotion — ang mukha mo ang nagtatakda ng punctuation ng pangungusap.',
  ),
  // 5 — predictions
  TourStep(
    id: 'translate_predictions',
    targetKey: TourKeys.translatePredictionChips,
    targetTab: 2,
    titleEn: 'Top predictions',
    titleFil: 'Nangungunang predictions',
    bodyEn: "The model's top 3 guesses with confidence.",
    bodyFil: 'Nangungunang 3 hula ng modelo at kumpiyansa.',
  ),
  // 6 — sentence builder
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
  // 7 — Speak
  TourStep(
    id: 'translate_speak',
    targetKey: TourKeys.translateSpeakButton,
    targetTab: 2,
    titleEn: 'Speak the sentence',
    titleFil: 'Pakinggan ang pangungusap',
    bodyEn: 'Tap to hear the full sentence read aloud.',
    bodyFil: 'Pindutin para marinig ang buong pangungusap.',
  ),
  // 8 — Save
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
  // 9 — interactive: Phrasebook tab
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
  // 10 — interactive: tap a speak button on phrasebook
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
  // 11 — interactive: Emergency tab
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
  // 12 — Send card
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
  // 13 — Share via app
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
  // 14 — Note (optional)
  TourStep(
    id: 'emergency_note',
    targetKey: TourKeys.emergencyNoteField,
    targetTab: 1,
    titleEn: 'Note (optional)',
    titleFil: 'Note (opsyonal)',
    bodyEn:
        'Add context to the alert — where you are, what happened. Included in the SMS as "Note: …".',
    bodyFil:
        'Magdagdag ng konteksto sa alert — kung nasaan ka, ano ang nangyari. Kasama sa SMS bilang "Note: …".',
  ),
  // 15 — GPS status
  TourStep(
    id: 'emergency_gps',
    targetKey: TourKeys.emergencyGpsStatus,
    targetTab: 1,
    titleEn: 'GPS status',
    titleFil: 'GPS status',
    bodyEn:
        'Shows the location lock. Green = GPS ready — your exact coordinates go into the SMS as a Google Maps link.',
    bodyFil:
        'Ipinapakita kung ready ang GPS. Berde = ready — ang eksaktong lokasyon mo ay ipapadala sa SMS bilang Google Maps link.',
  ),
  // 16 — Alert history
  TourStep(
    id: 'emergency_history',
    targetKey: TourKeys.emergencyHistory,
    targetTab: 1,
    titleEn: 'Alert history',
    titleFil: 'History ng alerts',
    bodyEn:
        'Every alert sent — including ones that failed. Tap to review who was notified and when.',
    bodyFil:
        'Lahat ng alert na naipadala — pati ang nabigo. Pindutin para makita kung sino at kailan.',
  ),
  // 17 — interactive: tap the "no contacts" banner → opens Emergency Setup
  TourStep(
    id: 'emergency_setup_open',
    targetKey: TourKeys.emergencyNoContacts,
    targetTab: 1,
    interactive: true,
    waitForSetupOpen: true,
    titleEn: 'Open Emergency Setup',
    titleFil: 'Buksan ang Emergency Setup',
    bodyEn:
        'Tap the orange banner to add your name, up to 3 emergency contacts, and GPS options.',
    bodyFil:
        'Pindutin ang orange banner para idagdag ang pangalan, hanggang 3 emergency contacts, at GPS options.',
  ),
  // 18 — Setup: Name
  TourStep(
    id: 'setup_name',
    targetKey: TourKeys.setupName,
    targetTab: 1,
    titleEn: 'Your name',
    titleFil: 'Pangalan mo',
    bodyEn:
        'This name appears in every alert SMS so your contacts know who needs help.',
    bodyFil:
        'Ang pangalang ito ay makikita sa bawat alert SMS para malaman ng contacts mo kung sino ang nangangailangan ng tulong.',
  ),
  // 19 — Setup: Contacts
  TourStep(
    id: 'setup_contacts',
    targetKey: TourKeys.setupAddContact,
    targetTab: 1,
    titleEn: 'Emergency contacts',
    titleFil: 'Emergency contacts',
    bodyEn:
        'Add up to 3 people. Tap "+ Add Contact" to enter a name and phone number.',
    bodyFil:
        'Magdagdag ng hanggang 3 tao. Pindutin ang "+ Add Contact" para maglagay ng pangalan at numero.',
  ),
  // 20 — Setup: GPS toggles
  TourStep(
    id: 'setup_gps',
    targetKey: TourKeys.setupGpsToggles,
    targetTab: 1,
    titleEn: 'GPS options',
    titleFil: 'GPS options',
    bodyEn:
        'Include GPS: attach a Google Maps link to the SMS.\nWait for accurate GPS: hold up to 60 s for a precise lock.',
    bodyFil:
        'Include GPS: maglakip ng Google Maps link sa SMS.\nWait for accurate GPS: maghintay hanggang 60 s para sa precise lock.',
  ),
  // 21 — interactive: tap Save → pops → tour advances
  TourStep(
    id: 'setup_save',
    targetKey: TourKeys.setupSaveButton,
    targetTab: 1,
    interactive: true,
    waitForSetupClose: true,
    titleEn: 'Save (optional)',
    titleFil: 'I-save (opsyonal)',
    bodyEn:
        'Tap Save to close and continue the tour. You can add your name and contacts any time from Settings → Emergency Setup.',
    bodyFil:
        'Pindutin ang Save para isara at magpatuloy sa tour. Maaari mong idagdag ang pangalan at contacts anumang oras mula sa Settings → Emergency Setup.',
  ),
  // 22 — interactive: Settings tab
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
  // 23 — Display language
  TourStep(
    id: 'settings_display_language',
    targetKey: TourKeys.settingsDisplayLanguage,
    targetTab: 4,
    titleEn: 'Display language',
    titleFil: 'Wika sa screen',
    bodyEn:
        'Choose the language shown on screen: English, Filipino, or Both. Applies to the sentence builder, labels, and tooltips.',
    bodyFil:
        'Piliin ang wikang makikita sa screen: English, Filipino, o Both. Nalalapat sa sentence builder, labels, at tooltips.',
  ),
  // 24 — Speech language
  TourStep(
    id: 'settings_speech_language',
    targetKey: TourKeys.settingsSpeechLanguage,
    targetTab: 4,
    titleEn: 'Speech language',
    titleFil: 'Wika ng boses',
    bodyEn:
        'The voice used by Speak. Can be different from the display language.',
    bodyFil:
        'Ang boses na ginagamit ng Speak. Maaaring iba sa wikang nakikita sa screen.',
  ),
  // 25 — Emergency Setup (Settings tile)
  TourStep(
    id: 'settings_emergency_setup',
    targetKey: TourKeys.settingsEmergencySetup,
    targetTab: 4,
    titleEn: 'Emergency Setup',
    titleFil: 'Emergency Setup',
    bodyEn: 'Same setup screen as before — reachable any time from Settings.',
    bodyFil: 'Parehong setup screen — maaabot anumang oras mula sa Settings.',
  ),
  // 26 — Show emotion
  TourStep(
    id: 'settings_show_emotion',
    targetKey: TourKeys.settingsShowEmotion,
    targetTab: 4,
    titleEn: 'Show emotion',
    titleFil: 'Ipakita ang emotion',
    bodyEn:
        'Turn face emotion detection on or off. When on, your face sets the sentence punctuation: ? for surprise, ! for negative, . for neutral.',
    bodyFil:
        'I-on o i-off ang face emotion detection. Kapag on, ang mukha mo ang nagtatakda ng punctuation: ? para sa gulat, ! para sa negatibo, . para sa neutral.',
  ),
  // 27 — Auto-speak
  TourStep(
    id: 'settings_auto_speak',
    targetKey: TourKeys.settingsAutoSpeak,
    targetTab: 4,
    titleEn: 'Auto-speak',
    titleFil: 'Auto-speak',
    bodyEn:
        'Automatically read each new sign aloud the moment it commits to the sentence.',
    bodyFil:
        'Awtomatikong binabasa ang bawat bagong sign pagka-commit nito sa pangungusap.',
  ),
  // 28 — Speech speed
  TourStep(
    id: 'settings_speech_speed',
    targetKey: TourKeys.settingsSpeechSpeed,
    targetTab: 4,
    titleEn: 'Speech speed',
    titleFil: 'Bilis ng pagsasalita',
    bodyEn: 'Adjust how fast the voice speaks: Slow, Normal, or Fast.',
    bodyFil: 'I-adjust ang bilis ng boses: Slow, Normal, o Fast.',
  ),
  // 29 — Dark mode
  TourStep(
    id: 'settings_dark_mode',
    targetKey: TourKeys.settingsDarkMode,
    targetTab: 4,
    titleEn: 'Dark mode',
    titleFil: 'Dark mode',
    bodyEn:
        'Switch between light and dark themes. Useful at night or in low light.',
    bodyFil:
        'Lumipat sa light o dark theme. Kapaki-pakinabang sa gabi o mahinang ilaw.',
  ),
  // 30 — Text size
  TourStep(
    id: 'settings_text_size',
    targetKey: TourKeys.settingsTextSize,
    targetTab: 4,
    titleEn: 'Text size',
    titleFil: 'Laki ng text',
    bodyEn: 'Adjust text size: Small, Medium, or Large. Affects the whole app.',
    bodyFil:
        'I-adjust ang laki ng text: Small, Medium, o Large. Nalalapat sa buong app.',
  ),
  // 31 — Clear history
  TourStep(
    id: 'settings_clear_history',
    targetKey: TourKeys.settingsClearHistory,
    targetTab: 4,
    titleEn: 'Clear history',
    titleFil: 'Burahin ang history',
    bodyEn: 'Delete all saved sentences from History. This cannot be undone.',
    bodyFil:
        'Burahin ang lahat ng naka-save na pangungusap sa History. Hindi na ito maibabalik.',
  ),
  // 32 — Replay tutorial
  TourStep(
    id: 'settings_replay_tutorial',
    targetKey: TourKeys.settingsReplayTutorial,
    targetTab: 4,
    titleEn: 'Replay tutorial',
    titleFil: 'Ulitin ang tutorial',
    bodyEn: 'Watch the 7-card intro and this tour again anytime.',
    bodyFil: 'Panoorin muli ang 7-card intro at ang tour na ito anumang oras.',
  ),
  // 33 — About Signify
  TourStep(
    id: 'settings_about',
    targetKey: TourKeys.settingsAbout,
    targetTab: 4,
    titleEn: 'About Signify',
    titleFil: 'Tungkol sa Signify',
    bodyEn: 'Version info, the AI models used, and the team behind Signify.',
    bodyFil:
        'Impormasyon ng version, ang mga AI models na ginagamit, at ang team sa likod ng Signify.',
  ),
  // 34 — Done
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
