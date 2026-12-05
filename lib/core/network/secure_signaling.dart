import 'dart:convert';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../crypto/session_manager.dart';
import 'simple_relay.dart';

class SecureSignaling {
  final SessionManager session;
  final String remoteId;
  final SimpleRelay? relay;

  SecureSignaling(this.session, this.remoteId, {this.relay});

  Future<void> sendSdp(String type, String sdp) async {
    final payload = jsonEncode({
      'type': 'webrtc',
      'action': type,
      'sdp': sdp,
    });
    final encrypted = await session.encrypt(remoteId, payload);

    if (relay != null) {
      await relay!.forward(remoteId, encrypted);
    } else {
      print('[Signaling] SDP cifrado pronto (${encrypted.length} bytes)');
    }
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
