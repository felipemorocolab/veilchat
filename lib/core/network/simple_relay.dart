import 'dart:typed_data';
import '../crypto/session_manager.dart';

class SimpleRelay {
  final SessionManager session;

  SimpleRelay(this.session);

  Future<void> forward(String destinationId, Uint8List ciphertext) async {
    print('Relay encaminhou ${ciphertext.length} bytes para $destinationId');
  }

  Future<String?> receive(Uint8List ciphertext, String fromId) async {
    try {
      return await session.decrypt(fromId, ciphertext);
    } catch (_) {
      return null;
    }
  }
}
