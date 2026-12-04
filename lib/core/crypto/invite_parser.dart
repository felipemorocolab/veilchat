import 'dart:convert';
import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';

class InviteParser {
  /// Extrai o payload JSON de um link veilchat://invite?data=...
  static Map<String, dynamic>? parseLink(String link) {
    try {
      final uri = Uri.parse(link);
      if (uri.scheme != 'veilchat' || uri.host != 'invite') return null;
      final data = uri.queryParameters['data'];
      if (data == null) return null;
      return jsonDecode(Uri.decodeComponent(data)) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Reconstrói um PreKeyBundle a partir do payload do convite.
  /// Nota: versão simplificada (sem one-time prekey e sem Kyber completo).
  static PreKeyBundle? bundleFromPayload(Map<String, dynamic> payload) {
    try {
      final regId = payload['regId'] as int;
      final identityBytes = base64Decode(payload['identity'] as String);
      final signedId = payload['signedPreKeyId'] as int;
      final signedBytes = base64Decode(payload['signedPreKey'] as String);
      final signatureBytes = base64Decode(payload['signature'] as String);

      return PreKeyBundle(
        registrationId: regId,
        deviceId: 1,
        signedPreKeyId: signedId,
        signedPreKeyPublic: signedBytes,
        signedPreKeySignature: signatureBytes,
        identityKey: identityBytes,
        // Kyber placeholder (libsignal exige os campos)
        kyberPreKeyId: 0,
        kyberPreKeyPublic: Uint8List(0),
        kyberPreKeySignature: Uint8List(0),
      );
    } catch (_) {
      return null;
    }
  }
}
