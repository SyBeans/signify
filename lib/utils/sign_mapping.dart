// Complete mapping of the 142 FSL labels to Filipino
//
// 106 original signs (space-separated) + 36 new custom signs captured by the
// team (underscore-separated). Both formats are handled. Underscores in the
// raw label are converted to spaces for display, but map keys use the RAW
// label exactly as it appears in labels.json.

/// 🆕 Display label: underscores → spaces for the 36 new custom signs.
/// UI display only. Voting/matching uses the raw label.
String _displayLabel(String raw) => raw.replaceAll('_', ' ');

const Map<String, String> englishToFilipino = {
  // ── Greetings & Basics ─────────────────────────────────────────────
  'GOOD MORNING': 'Magandang umaga',
  'GOOD AFTERNOON': 'Magandang hapon',
  'GOOD EVENING': 'Magandang gabi',
  'HELLO': 'Kumusta',
  'HOW ARE YOU': 'Kumusta ka?',
  'IM FINE': 'Mabuti naman ako',
  'NICE TO MEET YOU': 'Kinagagalak kong makilala ka',
  'THANK YOU': 'Salamat',
  'YOURE WELCOME': 'Walang anuman',
  'SEE YOU TOMORROW': 'Kita tayo bukas',

  // ── Understanding & Responses ──────────────────────────────────────
  'UNDERSTAND': 'Naiintindihan',
  'DON’T UNDERSTAND': 'Hindi naiintindihan',
  'DON\'T UNDERSTAND': 'Hindi naiintindihan',
  'KNOW': 'Alam',
  'DON’T KNOW': 'Hindi alam',
  'DON\'T KNOW': 'Hindi alam',
  'NO': 'Hindi',
  'YES': 'Oo',
  'WRONG': 'Mali',
  'CORRECT': 'Tama',
  'SLOW': 'Mabagal',
  'FAST': 'Mabilis',

  // ── Numbers ────────────────────────────────────────────────────────
  'ONE': 'Isa', 'TWO': 'Dalawa', 'THREE': 'Tatlo', 'FOUR': 'Apat',
  'FIVE': 'Lima', 'SIX': 'Anim', 'SEVEN': 'Pito', 'EIGHT': 'Walo',
  'NINE': 'Siyam', 'NINE ': 'Siyam', 'TEN': 'Sampu',

  // ── Months ─────────────────────────────────────────────────────────
  'JANUARY': 'Enero', 'FEBRUARY': 'Pebrero', 'MARCH': 'Marso', 'APRIL': 'Abril',
  'MAY': 'Mayo', 'JUNE': 'Hunyo', 'JULY': 'Hulyo', 'AUGUST': 'Agosto',
  'SEPTEMBER': 'Setyembre', 'OCTOBER': 'Oktubre',
  'NOVEMBER': 'Nobyembre', 'DECEMBER': 'Disyembre',

  // ── Days ───────────────────────────────────────────────────────────
  'MONDAY': 'Lunes', 'TUESDAY': 'Martes', 'WEDNESDAY': 'Miyerkules',
  'THURSDAY': 'Huwebes', 'FRIDAY': 'Biyernes', 'SATURDAY': 'Sabado',
  'SUNDAY': 'Linggo',
  'TODAY': 'Ngayon', 'TOMORROW': 'Bukas', 'YESTERDAY': 'Kahapon',

  // ── Family ─────────────────────────────────────────────────────────
  'FATHER': 'Tatay', 'MOTHER': 'Nanay',
  'SON': 'Anak na lalaki', 'DAUGHTER': 'Anak na babae',
  'GRANDFATHER': 'Lolo', 'GRANDMOTHER': 'Lola',
  'UNCLE': 'Tito', 'AUNTIE': 'Tita',
  'COUSIN': 'Pinsan', 'PARENTS': 'Mga magulang',

  // ── People ─────────────────────────────────────────────────────────
  'BOY': 'Batang lalaki', 'GIRL': 'Batang babae',
  'MAN': 'Lalaki', 'WOMAN': 'Babae',
  'DEAF': 'Bingi', 'HARD OF HEARING': 'Mahina ang pandinig',
  'WHEELCHAIR PERSON': 'Taong may wheelchair',
  'BLIND': 'Bulag', 'DEAF BLIND': 'Bingi at bulag', 'MARRIED': 'Kasal',

  // ── Colors ─────────────────────────────────────────────────────────
  'BLUE': 'Asul', 'GREEN': 'Berde', 'RED': 'Pula', 'BROWN': 'Kayumanggi',
  'BLACK': 'Itim', 'WHITE': 'Puti', 'YELLOW': 'Dilaw', 'ORANGE': 'Kahel',
  'GRAY': 'Kulay-abo', 'PINK': 'Rosas', 'VIOLET': 'Lila',
  'LIGHT': 'Maliwanag', 'DARK': 'Madilim',

  // ── Food & Drinks ──────────────────────────────────────────────────
  'BREAD': 'Tinapay', 'EGG': 'Itlog', 'FISH': 'Isda', 'MEAT': 'Karne',
  'CHICKEN': 'Manok', 'SPAGHETTI': 'Spaghetti', 'RICE': 'Kanin',
  'LONGANISA': 'Longganisa', 'SHRIMP': 'Hipon', 'CRAB': 'Alimango',
  'HOT': 'Mainit', 'COLD': 'Malamig', 'JUICE': 'Katas', 'MILK': 'Gatas',
  'COFFEE': 'Kape', 'TEA': 'Tsaa', 'BEER': 'Serbesa', 'WINE': 'Alak',
  'SUGAR': 'Asukal', 'NO SUGAR': 'Walang asukal',

  // ── 🆕 New signs (36) — keys match labels.json exactly ─────────────
  'ALRIGHT_NO_PROBLEM': 'Sige, walang problema',
  'ARE_YOU_OKAY': 'Okay ka lang ba?',
  'CALM_DOWN': 'Kumalma ka',
  'COME_LET\'S_EAT': 'Halika, kain na tayo',
  'CONGRATULATIONS': 'Binabati kita',
  'EXCUSE_ME': 'Paumanhin',
  'GOOD_JOB': 'Magaling',
  'HAPPY_BIRTHDAY': 'Maligayang kaarawan',
  'HOW': 'Paano',
  'HOW_OLD_ARE_YOU': 'Ilang taon ka na?',
  'I\'M_GOOD': 'Mabuti ako',
  'I\'M_NOT_VERY_WELL': 'Hindi ako masyadong okay',
  'I\'M_OKAY': 'Okay lang ako',
  'I\'M_SICK': 'May sakit ako',
  'I\'M_SORRY': 'Paumanhin',
  'IS_IT_ALRIGHT': 'Okay lang ba?',
  'IT\'S_ALRIGHT': 'Okay lang',
  'KEEP_WORKING': 'Magpatuloy ka sa trabaho',
  'MAYBE': 'Siguro',
  'MERRY_CHRISTMAS': 'Maligayang Pasko',
  'NEVER_GIVE_UP': 'Huwag kang sumuko',
  'PLEASE': 'Pakisuyo',
  'PLEASE_COME_HERE': 'Halika rito',
  'SEE_YOU': 'Kita tayo',
  'TAKE_CARE': 'Mag-ingat ka',
  'TRY_AGAIN': 'Subukan mo ulit',
  'WERE_THE_SAME': 'Pareho lang tayo',
  'WHAT\'S_UP': 'Ano ang balita?',
  'WHAT\'S_WRONG': 'Ano ang problema?',
  'WHAT_IS_YOUR_NAME': 'Ano ang pangalan mo?',
  'WHEN': 'Kailan',
  'WHERE_ARE_YOU': 'Nasaan ka?',
  'WHICH': 'Aling',
  'WHICH_ONE': 'Alin',
  'WHO_ARE_YOU': 'Sino ka?',
  'WHY': 'Bakit',
};

// ── 🆕 Question signs — display appends '?' uniformly ──────────────────
// Note: some Filipino values above already end with '?'. displayFilipino
// checks for that and does NOT double-append.
const Set<String> kQuestionSigns = {
  'HOW ARE YOU',
  'ARE_YOU_OKAY',
  'HOW_OLD_ARE_YOU',
  'IS_IT_ALRIGHT',
  'WHAT\'S_UP',
  'WHAT\'S_WRONG',
  'WHAT_IS_YOUR_NAME',
  'WHERE_ARE_YOU',
  'WHICH_ONE',
  'WHO_ARE_YOU',
  'WHY',
  'HOW',
  'WHEN',
  'WHICH',
};

// ── Bulletproof lookup function ────────────────────────────────────────
String getFilipino(String englishLabel) {
  String normalized = englishLabel.replaceAll('’', "'").trim().toUpperCase();
  if (englishToFilipino.containsKey(normalized)) {
    return englishToFilipino[normalized]!;
  }
  for (final entry in englishToFilipino.entries) {
    final key = entry.key.replaceAll('’', "'").trim().toUpperCase();
    if (key == normalized) return entry.value;
  }
  return englishLabel;
}

// ── 🆕 Display helpers ────────────────────────────────────────────────
/// English display: humanizes underscores and appends '?' for questions.
String displayEnglish(String rawLabel) {
  final humanized = _displayLabel(rawLabel);
  return kQuestionSigns.contains(rawLabel) ? '$humanized?' : humanized;
}

/// Filipino display: looks up the raw label, humanizes, and appends '?'
/// for questions — but does NOT double-append if the value already ends in '?'.
String displayFilipino(String rawLabel) {
  final fil = getFilipino(rawLabel);
  final humanized = fil == rawLabel ? _displayLabel(rawLabel) : fil;
  if (!kQuestionSigns.contains(rawLabel)) return humanized;
  return humanized.endsWith('?') ? humanized : '$humanized?';
}
