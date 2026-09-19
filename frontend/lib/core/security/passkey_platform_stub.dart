class PasskeyPlatform {
  static bool get isSupported => false;

  static Future<Map<String, dynamic>> create(Map<String, dynamic> options) {
    throw UnsupportedError('Passkey saat ini tersedia pada CEMTrack Web.');
  }

  static Future<Map<String, dynamic>> get(Map<String, dynamic> options) {
    throw UnsupportedError('Passkey saat ini tersedia pada CEMTrack Web.');
  }
}
