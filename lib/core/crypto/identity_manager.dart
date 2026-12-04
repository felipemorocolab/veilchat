import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';

/// Módulo de identidade criptográfica.
/// Gera e gerencia as chaves locais do usuário.
/// Nenhuma chave privada nunca sai do dispositivo.
class IdentityManager {
  IdentityKeyPair? _identityKeyPair;
  int? _registrationId;

  /// Inicializa ou carrega a identidade local.
  Future<void> initialize() async {
    // TODO: Carregar de armazenamento seguro (Keystore/Keychain)
    // Por enquanto, gera nova a cada execução (apenas para protótipo)
    _identityKeyPair = generateIdentityKeyPair();
    _registrationId = generateRegistrationId(false);
  }

  IdentityKeyPair get identityKeyPair {
    if (_identityKeyPair == null) {
      throw StateError('IdentityManager não inicializado');
    }
    return _identityKeyPair!;
  }

  int get registrationId => _registrationId ?? 0;

  /// Gera um PreKey Bundle para ser compartilhado via link/QR.
  /// Este bundle é o que permite o outro usuário iniciar a sessão (X3DH).
  Future<Map<String, dynamic>> generatePreKeyBundle() async {
    // Implementação simplificada — na prática usar PreKeyStore etc.
    final preKey = generatePreKeys(1, 1).first;
    final signedPreKey = generateSignedPreKey(identityKeyPair, 1);

    return {
      'identityKey': identityKeyPair.getPublicKey().serialize(),
      'registrationId': registrationId,
      'preKey': {
        'id': preKey.id,
        'publicKey': preKey.getKeyPair().publicKey.serialize(),
      },
      'signedPreKey': {
        'id': signedPreKey.id,
        'publicKey': signedPreKey.getKeyPair().publicKey.serialize(),
        'signature': signedPreKey.signature,
      },
    };
  }

  /// Serializa o bundle para um link compartilhável (base64 ou JSON compacto).
  String createInviteLink() {
    // TODO: Serializar o bundle + assinar
    return 'veilchat://invite?key=${Uri.encodeComponent('placeholder')}';
  }
}
