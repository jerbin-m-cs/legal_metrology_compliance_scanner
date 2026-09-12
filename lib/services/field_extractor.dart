import '../models/extracted_fields.dart';
import '../utils/fuzzy_match.dart';

/// Extracts structured Legal Metrology fields from raw OCR text.
///
/// Strategy (Flow B):
///   1. Strict regex for well-known label patterns
///   2. Fuzzy keyword matching when strict regex misses
///
/// Fully offline, no ML model, deterministic. Returns null for fields it
/// cannot confidently detect. Makes no compliance decision — the backend
/// rules engine does that.
class FieldExtractor {
  ExtractedFields extract(String rawText) {
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final flat = rawText.replaceAll(RegExp(r'\s+'), ' ').trim();

    return ExtractedFields(
      rawText: rawText,
      productName: _extractProductName(lines),
      manufacturer: _extractManufacturer(flat),
      countryOfOrigin: _extractCountryOfOrigin(flat),
      netQuantity: _extractNetQuantity(flat),
      mrp: _extractMrp(flat),
      mfgDate: _extractMfgDate(flat),
      expiryDate: _extractExpiryDate(flat),
      batchNumber: _extractBatchNumber(flat),
      fssaiNumber: _extractFssai(flat),
      consumerCarePhone: _extractPhone(flat),
      consumerCareEmail: _extractEmail(flat),
      ingredients: _extractIngredients(flat),
    );
  }

  // ---------------------------------------------------------------------------
  // Product name
  // ---------------------------------------------------------------------------

  /// Fuzzy check: does this line look like a known non-product keyword?
  bool _looksLikeNonProductKeyword(String line) {
    final lower = line.toLowerCase();
    for (final keyword in const [
      'ingredients',
      'nutrition',
      'allergen',
      'manufactured',
      'marketed',
      'consumer',
      'feedback',
      'fssai',
      'batch',
      'net qty',
      'net wt',
    ]) {
      // Allow up to 1 edit (typo tolerance) in the first word.
      final firstWord = lower.split(' ').first;
      if (FuzzyMatch.close(firstWord, keyword.split(' ').first)) {
        return true;
      }
    }
    return false;
  }

  String? _extractProductName(List<String> lines) {
    final skip = RegExp(
      r'^(ingredients|nutrition|mrp|net\s*qty|net\s*wt|batch|mfg|use\s*by|allergen|fssai|ssai|lic\.?\s*no|manufactured|packed|marketed|imported|for\s+feedback|consumer)',
      caseSensitive: false,
    );
    final int scanLimit = lines.length < 12 ? lines.length : 12;
    for (int i = 0; i < scanLimit; i++) {
      final line = lines[i];
      if (skip.hasMatch(line)) continue;
      if (_looksLikeNonProductKeyword(line)) continue;
      if (line.length < 3 || line.length > 60) continue;
      final letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '').length;
      if (letters < 3) continue;
      final words = line.split(RegExp(r'\s+'));
      if (words.length == 1 && line == line.toUpperCase() && line.length < 6) {
        continue;
      }
      return line;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Manufacturer
  // ---------------------------------------------------------------------------
  String? _extractManufacturer(String flat) {
    final match = RegExp(
      r'(?:manufactured|mfd\.?|packed|marketed|imported)\s+by\s*[:\-]?\s*(.{10,200}?)(?=\s*(?:s+a+i*|fssai|ssai|lic\.?\s*no|net\s*qty|nett?\s*wt|net\s*weight|mrp|batch|b\.?\s*no|mfg\.?\s*date|mfd\.?\s*dt|use\s*by|for\s+feedback|consumer|barcode|$))',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(flat);

    if (match == null) return null;
    var v = _clean(match.group(1));
    if (v == null) return null;
    if (v.length > 200) v = '${v.substring(0, 200)}...';
    return v;
  }

  // ---------------------------------------------------------------------------
  // Country of origin
  // ---------------------------------------------------------------------------
  String? _extractCountryOfOrigin(String flat) {
    final match = RegExp(
      r'(?:country\s+of\s+origin|country\s+of\s+manufacture|made\s+in|product\s+of)\s*[:\-]?\s*([A-Za-z][A-Za-z ]{2,40})',
      caseSensitive: false,
    ).firstMatch(flat);
    if (match == null) return null;
    return _clean(match.group(1));
  }

  // ---------------------------------------------------------------------------
  // Net quantity — strict regex, then fuzzy window
  // ---------------------------------------------------------------------------
  String? _extractNetQuantity(String flat) {
    // Strict: keyword followed by number+unit.
    final strict = RegExp(
      r'(?:net\s*(?:qty|wt|weight|volume|content|contents)|nett?\s*(?:wt|weight|qty))\.?\s*[:\-]?\s*(\d+(?:\.\d+)?\s*(?:g|kg|mg|ml|l|gm|gms|grams?|litres?|liters?|mls?))',
      caseSensitive: false,
    ).firstMatch(flat);
    if (strict != null) return _clean(strict.group(1));

    // Looser: number+unit appears within 40 chars AFTER a "net" keyword.
    final keyword = RegExp(
      r'(?:net\s*qty|net\s*wt|nett?\s*wt|net\s*weight)',
      caseSensitive: false,
    ).firstMatch(flat);

    if (keyword != null) {
      final int start = keyword.end;
      final int end = (start + 40) > flat.length ? flat.length : start + 40;
      final String window = flat.substring(start, end);
      final m = RegExp(
        r'(\d+(?:\.\d+)?\s*(?:g|kg|mg|ml|l|gm|gms|grams?|litres?|liters?|mls?))',
        caseSensitive: false,
      ).firstMatch(window);
      if (m != null) return _clean(m.group(1));
    }

    // Final fallback: number+unit whose preceding 30 chars contain "net".
    final quantity = RegExp(
      r'(\d+(?:\.\d+)?\s*(?:g|kg|mg|ml|l|gm|gms|grams?|litres?|liters?|mls?))',
      caseSensitive: false,
    ).allMatches(flat);
    for (final m in quantity) {
      final int start = m.start;
      final int from = start - 30 < 0 ? 0 : start - 30;
      final String window = flat.substring(from, start).toLowerCase();
      if (window.contains('net') ||
          window.contains('nett') ||
          window.contains('qty') ||
          window.contains('wt')) {
        return _clean(m.group(1));
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // MRP — strict first, then ₹ / Rs fallback
  // ---------------------------------------------------------------------------
  String? _extractMrp(String flat) {
    final strict = RegExp(
      r'(?:mrp|m\.r\.p\.?|maximum\s+retail\s+price)\s*[:\-]?\s*[₹rs\.\s]*(\d+(?:\.\d{1,2})?)',
      caseSensitive: false,
    ).firstMatch(flat);
    if (strict != null) return _clean(strict.group(1));

    final rupee = RegExp(
      r'[₹]\s*(\d+(?:\.\d{1,2})?)|rs\.?\s*(\d+(?:\.\d{1,2})?)',
      caseSensitive: false,
    ).firstMatch(flat);
    if (rupee != null) {
      return _clean(rupee.group(1) ?? rupee.group(2));
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Mfg date
  // ---------------------------------------------------------------------------
  String? _extractMfgDate(String flat) {
    final match = RegExp(
      r'(?:mfg\.?\s*date|mfd\.?\s*dt\.?|mfd\.?\s*\d|manufactured\s+on|pkd\.?|packed\s+on)\s*[:\-]?\s*(\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{2,4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})',
      caseSensitive: false,
    ).firstMatch(flat);
    if (match == null) return null;
    return _clean(match.group(1));
  }

  // ---------------------------------------------------------------------------
  // Expiry date
  // ---------------------------------------------------------------------------
  String? _extractExpiryDate(String flat) {
    final match = RegExp(
      r'(?:use\s*by|best\s*before|expiry|exp\.?\s*date|expires?\s+on)\s*[:\-]?\s*(\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{2,4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})',
      caseSensitive: false,
    ).firstMatch(flat);
    if (match == null) return null;
    return _clean(match.group(1));
  }

  // ---------------------------------------------------------------------------
  // Batch number
  // ---------------------------------------------------------------------------
  String? _extractBatchNumber(String flat) {
    final match = RegExp(
      r'(?:batch\s*(?:no|number)?|b\.?\s*no\.?|lot\s*(?:no|number)?)\.?\s*[:\-]?\s*([A-Za-z0-9][A-Za-z0-9\.\-/]{3,30})',
      caseSensitive: false,
    ).firstMatch(flat);
    if (match == null) return null;

    var v = _clean(match.group(1));
    if (v == null) return null;

    // Some OCR outputs repeat the "B.NO." prefix inside the value.
    v = v.replaceFirst(RegExp(r'^B\.?\s*NO\.?\s*', caseSensitive: false), '');
    return v.trim().isEmpty ? null : v;
  }

  // ---------------------------------------------------------------------------
  // FSSAI
  // ---------------------------------------------------------------------------
  String? _extractFssai(String flat) {
    final match = RegExp(
      r'(?:fssai|ssai|lic\.?\s*no\.?|license\s*no\.?)\s*[:\-]?\s*(\d{10,14})',
      caseSensitive: false,
    ).firstMatch(flat);
    if (match == null) return null;
    return _clean(match.group(1));
  }

  // ---------------------------------------------------------------------------
  // Consumer phone
  // ---------------------------------------------------------------------------
  String? _extractPhone(String flat) {
    final tollFree = RegExp(
      r'(\b1800[\s\-]?\d{2,4}[\s\-]?\d{3,4}\b)',
    ).firstMatch(flat);
    if (tollFree != null) return _clean(tollFree.group(1));

    final indian = RegExp(
      r'(\+91[\s\-]?\d{5}[\s\-]?\d{5}|\b[6-9]\d{9}\b)',
    ).firstMatch(flat);
    if (indian != null) return _clean(indian.group(1));

    // Looser fallback: any 10-11 digit sequence with 1800 prefix or
    // 5-5 grouping typical of Indian toll-free numbers.
    final loose = RegExp(
      r'(\d{4}[\s\-]?\d{2}[\s\-]?\d{3,4}\b)',
    ).firstMatch(flat);
    if (loose != null) return _clean(loose.group(1));

    return null;
  }

  // ---------------------------------------------------------------------------
  // Consumer email
  // ---------------------------------------------------------------------------
  String? _extractEmail(String flat) {
    // Standard form.
    final strict = RegExp(
      r'([A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,})',
    ).firstMatch(flat);
    if (strict != null) return _clean(strict.group(1))?.replaceAll(' ', '');

    // OCR often reads "CONSUMER FEEDBACK@PEPSICO COM" with a space.
    final loose = RegExp(
      r'([A-Za-z0-9._%+\-]+)\s*@\s*([A-Za-z0-9.\-]+)\s*[\.,]\s*([A-Za-z]{2,})',
    ).firstMatch(flat);
    if (loose != null) {
      final local = loose.group(1) ?? '';
      final domain = loose.group(2) ?? '';
      final tld = loose.group(3) ?? '';
      return _clean('$local@$domain.$tld');
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Ingredients
  // ---------------------------------------------------------------------------
  String? _extractIngredients(String flat) {
    final match = RegExp(
      r'ingredients?\s*[:\-]\s*(.+?)(?=\s*(?:allergen\s*advice|allergen|nutrition(?:al)?\s*information|mrp|net\s*qty|nett?\s*wt|for\s+feedback|consumer\s+services|manufactured\s+by|$))',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(flat);
    if (match == null) return null;
    return _clean(match.group(1));
  }

  // ---------------------------------------------------------------------------
  // Helper: trim, collapse whitespace, strip trailing punctuation
  // ---------------------------------------------------------------------------
  String? _clean(String? input) {
    if (input == null) return null;
    var s = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    s = s.replaceAll(RegExp(r'[,;\.\s]+$'), '');
    if (s.isEmpty) return null;
    if (s.length > 200) s = '${s.substring(0, 200)}...';
    return s;
  }
}
