import 'package:libsignal/libsignal.dart';

/// Gerenciador de sessões criptográficas.
/// Usa o Signal Protocol (X3DH + Double Ratchet) via libsignal.
class SessionManager {
  final IdentityManager identityManager;
  // Em produção: SessionStore, PreKeyStore, etc. persistentes
  final Map<String, SessionCipher> _sessions = {};

  SessionManager(this.identityManager);

  /// Processa um PreKey Bundle recebido e estabelece a sessão.
  Future<void> establishSession(String remoteId, Map<String, dynamic> bundle) async {
    // TODO: Implementar processPreKeyBundle com as stores corretas
    // Por enquanto, placeholder para o protótipo
    print('Estabelecendo sessão com $remoteId');
  }

  /// Cifra uma mensagem para um contato.
  Future<Uint8List> encrypt(String remoteId, String plaintext) async {
    // TODO: Usar SessionCipher.encrypt
    return Uint8List.fromList(plaintext.codeUnits); // placeholder
  }

  /// Decifra uma mensagem.
  Future<String> decrypt(String remoteId, Uint8List ciphertext) async {
    // TODO: Usar SessionCipher.decrypt
    return String.fromCharCodes(ciphertext); // placeholder
  }
}
