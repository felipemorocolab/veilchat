import 'dart:typed_data';
import '../crypto/session_manager.dart';

/// Relay cego (sealed-sender style).
/// O relay não conhece o remetente nem o conteúdo.
/// Ele só encaminha blobs cifrados para um destino opaco.
class SimpleRelay {
  final SessionManager session;

  SimpleRelay(this.session);

  /// Encaminha um blob cifrado sem saber quem enviou.
  /// destinationId é um identificador opaco (não um ID permanente).
  Future<void> forward(String destinationId, Uint8List ciphertext) async {
    // Em produção este ponto faria o envio para o relay real.
    // Aqui apenas registramos que o blob foi encaminhado sem metadados.
    print('[Relay] encaminhou ${ciphertext.length} bytes para destino opaco');
  }

  /// Recebe um blob e tenta descriptografar.
  /// O relay não sabe de quem veio — só o SessionManager tenta.
  Future<String?> receive(Uint8List ciphertext, String remoteId) async {
    try {
      return await session.decrypt(remoteId, ciphertext);
    } catch (_) {
      return null;
    }
  }
}
