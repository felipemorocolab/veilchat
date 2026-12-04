import 'dart:convert';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../crypto/session_manager.dart';

class SecureSignaling {
  final SessionManager session;
  final String remoteId;

  SecureSignaling(this.session, this.remoteId);

  Future<void> sendSdp(String type, String sdp) async {
    final payload = jsonEncode({
      'type': 'webrtc',
      'action': type,
      'sdp': sdp,
    });
    final encrypted = await session.encrypt(remoteId, payload);
    print('SDP cifrado enviado (${encrypted.length} bytes)');
  }

  Future<Map<String, dynamic>?> receiveAndDecrypt(Uint8List ciphertext) async {
    try {
      final plaintext = await session.decrypt(remoteId, ciphertext);
      return jsonDecode(plaintext) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
