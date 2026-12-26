/// تبدیل اعداد لاتین به ارقام فارسی/عربی و برعکس — برای نمایش درست اعداد
/// در متن راست‌به‌چپ (معادل app/core/format.py در نسخهٔ پایتون).

const Map<String, String> _latinToPersian = {
  '0': '۰',
  '1': '۱',
  '2': '۲',
  '3': '۳',
  '4': '۴',
  '5': '۵',
  '6': '۶',
  '7': '۷',
  '8': '۸',
  '9': '۹',
};

final Map<String, String> _persianToLatin = {
  for (final e in _latinToPersian.entries) e.value: e.key,
};

/// هر عددی (int، double یا رشته) را به رقم‌های فارسی تبدیل می‌کند.
String toPersianDigits(Object value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (final ch in s.split('')) {
    buffer.write(_latinToPersian[ch] ?? ch);
  }
  return buffer.toString();
}

/// رشتهٔ حاوی رقم‌های فارسی/عربی را به رقم‌های لاتین برمی‌گرداند.
String toAsciiDigits(String value) {
  final buffer = StringBuffer();
  for (final ch in value.split('')) {
    buffer.write(_persianToLatin[ch] ?? ch);
  }
  return buffer.toString();
}
