import 'dart:convert';
import 'dart:js_interop';

@JS('cemTrackPasskeySupported')
external JSBoolean _isSupported();

@JS('cemTrackPasskeyCreate')
external JSPromise<JSString> _create(JSString options);

@JS('cemTrackPasskeyGet')
external JSPromise<JSString> _get(JSString options);

class PasskeyPlatform {
  static bool get isSupported => _isSupported().toDart;

  static Future<Map<String, dynamic>> create(Map<String, dynamic> options) =>
      _createCredential(options);

  static Future<Map<String, dynamic>> get(Map<String, dynamic> options) =>
      _getCredential(options);

  static Future<Map<String, dynamic>> _createCredential(
      Map<String, dynamic> options) async {
    final response = await _create(jsonEncode(options).toJS).toDart;
    return Map<String, dynamic>.from(jsonDecode(response.toDart) as Map);
  }

  static Future<Map<String, dynamic>> _getCredential(
      Map<String, dynamic> options) async {
    final response = await _get(jsonEncode(options).toJS).toDart;
    return Map<String, dynamic>.from(jsonDecode(response.toDart) as Map);
  }
}
