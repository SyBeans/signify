import 'package:flutter/foundation.dart';
import '../services/database_service.dart';

class TranslationEntry {
  final int? id;
  final String english;
  final String filipino;
  final String emotion;
  final double confidence;
  final bool isFavorite;
  final DateTime time;

  TranslationEntry({
    this.id,
    required this.english,
    required this.filipino,
    required this.emotion,
    this.confidence = 0.8,
    this.isFavorite = false,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}

class Contact {
  String name;
  String phone;
  Contact({required this.name, required this.phone});
}

class EmergencyAlertEntry {
  final int? id;
  final DateTime time;
  final String message;
  final String recipients; // e.g. "Mom (+63...), Dad (+63...)"
  final bool success; // true = handed to the phone's SMS system
  final String detail; // error text when it failed
  final bool hasGps;

  EmergencyAlertEntry({
    this.id,
    DateTime? time,
    required this.message,
    required this.recipients,
    required this.success,
    this.detail = '',
    this.hasGps = false,
  }) : time = time ?? DateTime.now();
}

/// Sentence case for the sentence builder: the first letter is uppercase and
/// everything after it is lowercase ("GOOD MORNING THANK YOU" -> "Good morning
/// thank you", "Magandang umaga Salamat" -> "Magandang umaga salamat").
/// A lone "I" (and I'm / I'll / I'd / I've) stays uppercase.
String _sentenceCase(String text) {
  if (text.isEmpty) return text;
  var t = text.toLowerCase();
  t = t.replaceAllMapped(RegExp(r"\bi\b"), (_) => 'I');
  return t[0].toUpperCase() + t.substring(1);
}

class AppState extends ChangeNotifier {
  final _db = DatabaseService();

  // Settings defaults
  String userName = ''; // empty until the user sets it
  String displayLanguage = 'both'; // 'eng' | 'both' | 'fil'
  String speechLanguage = 'eng'; // 'eng' | 'fil'
  bool showEmotion = true;
  bool autoSpeak = true;
  String speechSpeed = 'normal'; // 'slow' | 'normal' | 'fast'
  bool darkMode = false;
  String textSize = 'M'; // 'S' | 'M' | 'L'
  bool includeGps = true;
  bool waitAccurateGps = true;

  // First-launch tutorial + start gate
  bool settingsLoaded = false;
  bool onboardingDone = false;

  /// Name used in emergency messages (fallback when no name is set).
  String get alertName => userName.trim().isEmpty ? 'Someone' : userName.trim();

  List<Contact> contacts = [];
  List<TranslationEntry> history = [];
  List<EmergencyAlertEntry> emergencyAlerts = [];
  Set<String> phrasebookFavs = {};

  // Live sentence builder
  final List<Map<String, String>> sentence = []; // {en, fil, emotion}
  String? lastDetectedSign;
  double lastSignConfidence = 0.0;
  String currentEmotion = 'Neutral';
  double currentEmotionConfidence = 0.0;

  // 🆕 Sentence emotion = mode (most common) of the per-word emotions.
  // Each word stored its own emotion at commit time (frozen currentEmotion
  // when that word committed). Falls back to the live currentEmotion when
  // the sentence is empty. This is what the sentence-builder chip shows —
  // NOT the live face — so it doesn't flicker when you relax.
  String get sentenceEmotion {
    if (sentence.isEmpty) return currentEmotion;
    final counts = <String, int>{};
    for (final s in sentence) {
      final e = s['emotion'] ?? 'Neutral';
      counts[e] = (counts[e] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  // 🆕 FSL grammar punctuation from the sentence emotion:
  //   Surprise (raised brows) → ?   (yes/no question)
  //   Negative (furrowed)     → !   (emphasis)
  //   Positive / Neutral       → .   (statement)
  String get sentencePunctuation {
    if (sentence.isEmpty) return '';
    switch (sentenceEmotion) {
      case 'Surprise':
        return '?';
      case 'Negative':
        return '!';
      default:
        return '.';
    }
  }

  // 🆕 The sentence text now ends with the emotion-driven punctuation.
  // The endsWith guard prevents double-punctuation: question signs like
  // WHY? already end with '?' (from displayEnglish) → no '?.' or '?!' added.
  String get englishSentence {
    if (sentence.isEmpty) return '';
    final base = _sentenceCase(sentence.map((e) => e['en'] ?? '').join(' '));
    if (base.isEmpty) return base;
    if (base.endsWith('?') || base.endsWith('!') || base.endsWith('.')) {
      return base;
    }
    return '$base$sentencePunctuation';
  }

  String get filipinoSentence {
    if (sentence.isEmpty) return '';
    final base = _sentenceCase(sentence.map((e) => e['fil'] ?? '').join(' '));
    if (base.isEmpty) return base;
    if (base.endsWith('?') || base.endsWith('!') || base.endsWith('.')) {
      return base;
    }
    return '$base$sentencePunctuation';
  }

  AppState() {
    _loadAllData().whenComplete(() {
      settingsLoaded = true;
      notifyListeners();
    });
  }

  Future<void> _loadAllData() async {
    // 1. Load Settings
    final savedSettings = await _db.getSettings();
    if (savedSettings.isNotEmpty) {
      displayLanguage = savedSettings['displayLanguage'] ?? 'both';
      speechLanguage = savedSettings['speechLanguage'] ?? 'eng';
      showEmotion = (savedSettings['showEmotion'] ?? 'true') == 'true';
      autoSpeak = (savedSettings['autoSpeak'] ?? 'true') == 'true';
      speechSpeed = savedSettings['speechSpeed'] ?? 'normal';
      darkMode = savedSettings['darkMode'] == 'true';
      textSize = savedSettings['textSize'] ?? 'M';
      userName = savedSettings['userName'] ?? '';
      includeGps = (savedSettings['includeGps'] ?? 'true') == 'true';
      waitAccurateGps = (savedSettings['waitAccurateGps'] ?? 'true') == 'true';
      onboardingDone = savedSettings['onboardingDone'] == 'true';
    }

    // 2. Load History
    history = await _db.getTranslations();

    // 3. Load Contacts
    final savedContacts = await _db.getContacts();
    contacts = savedContacts; // empty on a fresh install (no fake contacts)

    // 4. Load Favorites
    phrasebookFavs = await _db.getPhrasebookFavs();

    // 5. Load Emergency Alert History
    emergencyAlerts = await _db.getEmergencyAlerts();

    notifyListeners();
  }

  // ── Live Sign Capture ──
  void addToSentence(String en, String fil, String emotion) {
    sentence.add({'en': en, 'fil': fil, 'emotion': emotion});
    lastDetectedSign = en;
    notifyListeners();
  }

  void setSignState(String label, double confidence) {
    lastDetectedSign = label;
    lastSignConfidence = confidence;
    notifyListeners();
  }

  void setEmotion(String emotion, double confidence) {
    currentEmotion = emotion;
    currentEmotionConfidence = confidence;
    notifyListeners();
  }

  void backspace() {
    if (sentence.isNotEmpty) {
      sentence.removeLast();
      notifyListeners();
    }
  }

  void clearSentence() {
    sentence.clear();
    notifyListeners();
  }

  // ── History Operations ──
  Future<void> saveSentence() async {
    if (sentence.isEmpty) return;
    final entry = TranslationEntry(
      english: englishSentence,
      filipino: filipinoSentence,
      // 🆕 Save the SENTENCE emotion (mode of the per-word emotions) — not
      // the live currentEmotion (which could be Neutral if you relaxed
      // before tapping Save). Keeps History consistent with the punctuation.
      emotion: sentenceEmotion,
      confidence: lastSignConfidence,
    );
    final id = await _db.insertTranslation(entry);
    history.insert(
      0,
      TranslationEntry(
        id: id,
        english: entry.english,
        filipino: entry.filipino,
        emotion: entry.emotion,
        confidence: entry.confidence,
        time: entry.time,
      ),
    );
    sentence.clear();
    notifyListeners();
  }

  Future<void> toggleHistoryFav(TranslationEntry entry) async {
    if (entry.id == null) return;
    final newFav = !entry.isFavorite;
    await _db.toggleFavorite(entry.id!, newFav);

    final index = history.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      final old = history[index];
      history[index] = TranslationEntry(
        id: old.id,
        english: old.english,
        filipino: old.filipino,
        emotion: old.emotion,
        confidence: old.confidence,
        isFavorite: newFav,
        time: old.time,
      );
      notifyListeners();
    }
  }

  Future<void> clearHistory() async {
    await _db.clearHistory();
    history.clear();
    notifyListeners();
  }

  // ── Phrasebook Operations ──
  Future<void> togglePhrasebookFav(String english) async {
    final isFav = phrasebookFavs.contains(english);
    await _db.togglePhraseFav(english, !isFav);
    if (isFav) {
      phrasebookFavs.remove(english);
    } else {
      phrasebookFavs.add(english);
    }
    notifyListeners();
  }

  // ── Emergency Alert History ──
  Future<void> addEmergencyAlert(EmergencyAlertEntry entry) async {
    final id = await _db.insertEmergencyAlert(entry);
    emergencyAlerts.insert(
      0,
      EmergencyAlertEntry(
        id: id,
        time: entry.time,
        message: entry.message,
        recipients: entry.recipients,
        success: entry.success,
        detail: entry.detail,
        hasGps: entry.hasGps,
      ),
    );
    notifyListeners();
  }

  Future<void> clearEmergencyAlerts() async {
    await _db.clearEmergencyAlerts();
    emergencyAlerts.clear();
    notifyListeners();
  }

  // ── Emergency Operations ──
  Future<void> saveContacts(List<Contact> newContacts) async {
    await _db.clearContacts();
    for (final c in newContacts) {
      await _db.saveContact(c);
    }
    contacts = newContacts;
    notifyListeners();
  }

  // ── Setters (Saves to SQLite) ──
  Future<void> saveSetting(String key, String value) async {
    await _db.saveSetting(key, value);
  }

  void setDisplayLanguage(String v) {
    displayLanguage = v;
    saveSetting('displayLanguage', v);
    notifyListeners();
  }

  void setSpeechLanguage(String v) {
    speechLanguage = v;
    saveSetting('speechLanguage', v);
    notifyListeners();
  }

  void setShowEmotion(bool v) {
    showEmotion = v;
    // 🆕 Reset live emotion when turning the emotion model off so the
    // sentence-builder line doesn't display a stale label from the last
    // time the model ran. History entries keep their recorded emotion.
    if (!v) {
      currentEmotion = 'Neutral';
      currentEmotionConfidence = 0.0;
    }
    saveSetting('showEmotion', v.toString());
    notifyListeners();
  }

  void setAutoSpeak(bool v) {
    autoSpeak = v;
    saveSetting('autoSpeak', v.toString());
    notifyListeners();
  }

  void setSpeechSpeed(String v) {
    speechSpeed = v;
    saveSetting('speechSpeed', v);
    notifyListeners();
  }

  void setDarkMode(bool v) {
    darkMode = v;
    saveSetting('darkMode', v.toString());
    notifyListeners();
  }

  void setTextSize(String v) {
    textSize = v;
    saveSetting('textSize', v);
    notifyListeners();
  }

  void setUserName(String v) {
    userName = v;
    saveSetting('userName', v);
    notifyListeners();
  }

  void setIncludeGps(bool v) {
    includeGps = v;
    saveSetting('includeGps', v.toString());
    notifyListeners();
  }

  void setWaitAccurateGps(bool v) {
    waitAccurateGps = v;
    saveSetting('waitAccurateGps', v.toString());
    notifyListeners();
  }

  void setOnboardingDone() {
    onboardingDone = true;
    saveSetting('onboardingDone', 'true');
    notifyListeners();
  }
}
