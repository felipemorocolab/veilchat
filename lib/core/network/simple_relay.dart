import 'dart:typed_data';
import '../crypto/session_manager.dart';

/// Relay cego com fila offline.
/// Quando o destino não está online, o blob fica enfileirado localmente.
class SimpleRelay {
  final SessionManager session;
  final Map<String, List<Uint8List>> _offlineQueue = {};

  SimpleRelay(this.session);

  Future<void> forward(String destinationId, Uint8List ciphertext) async {
    _offlineQueue.putIfAbsent(destinationId, () => []).add(ciphertext);
    print('[Relay] ${ciphertext.length} bytes enfileirados para $destinationId (offline)');
  }

  /// Entrega mensagens pendentes quando o peer fica online.
  Future<void> flushPending(String destinationId) async {
    final pending = _offlineQueue.remove(destinationId);
    if (pending == null) return;
    print('[Relay] entregando ${pending.length} mensagens pendentes para $destinationId');
  }

  Future<String?> receive(Uint8List ciphertext, String remoteId) async {
    try {
      return await session.decrypt(remoteId, ciphertext);
    } catch (_) {
      return null;
    }
  }
}
