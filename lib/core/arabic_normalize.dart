/// Normalises text for search so Arabic spelling variants still match:
/// strips diacritics and tatweel, unifies alef/hamza forms, taa marbuta and
/// alef maqsura, and lower-cases Latin text.
String normalizeForSearch(String input) {
  var s = input.trim().toLowerCase();
  s = s.replaceAll(RegExp('[ً-ٰٟـ]'), ''); // harakat, tatweel
  s = s.replaceAll(RegExp('[إأآٱ]'), 'ا');
  s = s.replaceAll('ة', 'ه');
  s = s.replaceAll('ى', 'ي');
  s = s.replaceAll('ؤ', 'و');
  s = s.replaceAll('ئ', 'ي');
  // "المكتبة" should also match "مكتبة": drop a leading definite article.
  s = s
      .split(RegExp(r'\s+'))
      .map((w) {
        return w.length > 3 && w.startsWith('ال') ? w.substring(2) : w;
      })
      .join(' ');
  return s;
}
