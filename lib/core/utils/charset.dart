import 'dart:convert';
import 'dart:typed_data';

abstract final class Charset {
  static const int _sniffBytes = 1024;

  static const Map<int, int> _windows1252High = {
    0x80: 0x20AC,
    0x82: 0x201A,
    0x83: 0x0192,
    0x84: 0x201E,
    0x85: 0x2026,
    0x86: 0x2020,
    0x87: 0x2021,
    0x88: 0x02C6,
    0x89: 0x2030,
    0x8A: 0x0160,
    0x8B: 0x2039,
    0x8C: 0x0152,
    0x8E: 0x017D,
    0x91: 0x2018,
    0x92: 0x2019,
    0x93: 0x201C,
    0x94: 0x201D,
    0x95: 0x2022,
    0x96: 0x2013,
    0x97: 0x2014,
    0x98: 0x02DC,
    0x99: 0x2122,
    0x9A: 0x0161,
    0x9B: 0x203A,
    0x9C: 0x0153,
    0x9E: 0x017E,
    0x9F: 0x0178,
  };
  static const Set<String> _windows1252Names = {'cp1252', 'iso-8859-1', 'iso8859-1', 'iso_8859-1', 'l1', 'latin-1', 'latin1', 'windows-1252'};

  static final RegExp _declared = RegExp(r'''(?:charset|encoding)\s*=\s*["']?([A-Za-z0-9_.:\-]+)''', caseSensitive: false);

  static String decode(Uint8List bytes, {String? contentType}) {
    final declared = _declaredIn(contentType) ?? _declaredIn(latin1.decode(bytes.length > _sniffBytes ? Uint8List.sublistView(bytes, 0, _sniffBytes) : bytes));
    return declared != null && _windows1252Names.contains(declared.toLowerCase()) ? String.fromCharCodes([for (final byte in bytes) _windows1252High[byte] ?? byte]) : utf8.decode(bytes, allowMalformed: true);
  }

  static String? _declaredIn(String? text) => text == null ? null : _declared.firstMatch(text)?.group(1);
}
