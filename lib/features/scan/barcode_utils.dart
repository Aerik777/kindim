/// Turns raw scanner or keyboard text into a product barcode (GTIN).
///
/// Accepts EAN-8, UPC-A (12), EAN-13 and GTIN-14 digits, and GS1 Digital Link
/// QR codes such as `https://id.gs1.org/01/09506000134352`.
/// Returns null if the text isn't a valid product code.
String? extractGtin(String raw) {
  final text = raw.trim().replaceAll(' ', '');

  // GS1 Digital Link QR: the GTIN follows "/01/".
  final link = RegExp(r'/01/(\d{8,14})(?:[/?#]|$)').firstMatch(text);
  final digits = link?.group(1) ?? text;

  if (!isValidGtin(digits)) return null;
  return _shorten(digits);
}

/// True if [code] is 8, 12, 13 or 14 digits with a correct GS1 check digit.
bool isValidGtin(String code) {
  if (!RegExp(r'^\d+$').hasMatch(code)) return false;
  if (![8, 12, 13, 14].contains(code.length)) return false;

  final digits = code.split('').map(int.parse).toList();
  final check = digits.removeLast();
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    // Weights 3,1,3,1... counted from the right, next to the check digit.
    final weight = (digits.length - i).isOdd ? 3 : 1;
    sum += digits[i] * weight;
  }
  return (10 - sum % 10) % 10 == check;
}

/// GTIN-14 with a leading 0 is the same product as the EAN-13 without it.
/// Using one form keeps the product cache and Open Food Facts lookups consistent.
String _shorten(String code) =>
    code.length == 14 && code.startsWith('0') ? code.substring(1) : code;

/// Ignores the same code read again within [window] (plans.md §8.1: 2 seconds).
/// The camera reports a barcode many times per second while it is in view.
class ScanDebouncer {
  ScanDebouncer({
    this.window = const Duration(seconds: 2),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration window;
  final DateTime Function() _clock;
  String? _lastCode;
  DateTime? _lastTime;

  /// Returns true if [code] should be handled now.
  bool accept(String code) {
    final now = _clock();
    final last = _lastTime;
    if (code == _lastCode && last != null && now.difference(last) < window) {
      return false;
    }
    _lastCode = code;
    _lastTime = now;
    return true;
  }
}
