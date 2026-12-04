import 'dart:convert';
import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';

/// Gerenciador de sessões usando o Signal Protocol oficial (libsignal).
/// Usa stores em memória para o protótipo. Em produção, persistir com Drift/SQLCipher.
class SessionManager {
  late final ProtocolAddress localAddress;
  late final InMemorySessionStore sessionStore;
  late final InMemoryIdentityKeyStore identityStore;
  late final InMemoryPreKeyStore preKeyStore;
  late final InMemorySignedPreKeyStore signedPreKeyStore;
  late final InMemoryKyberPreKeyStore kyberPreKeyStore;

  final IdentityManager identityManager;

  SessionManager(this.identityManager);

  Future<void> initialize() async {
    await LibSignal.init();

    final identity = identityManager.identityKeyPair;
    final regId = identityManager.registrationId;

    localAddress = ProtocolAddress(name: 'local', deviceId: 1);
    sessionStore = InMemorySessionStore();
    identityStore = InMemoryIdentityKeyStore(identity, regId);
    preKeyStore = InMemoryPreKeyStore();
    signedPreKeyStore = InMemorySignedPreKeyStore();
    kyberPreKeyStore = InMemoryKyberPreKeyStore();

    // Gera algumas prekeys de exemplo
    final preKeys = generatePreKeys(1, 10);
    for (final pk in preKeys) {
      await preKeyStore.storePreKey(pk.id, pk);
    }
    final signed = generateSignedPreKey(identity, 1);
    await signedPreKeyStore.storeSignedPreKey(signed.id, signed);
  }

  /// Estabelece sessão a partir de um PreKeyBundle remoto.
  Future<void> establishSession(String remoteId, PreKeyBundle bundle) async {
    final remoteAddress = ProtocolAddress(name: remoteId, deviceId: 1);
    final builder = SessionBuilder(
      localAddress: localAddress,
      sessionStore: sessionStore,
      identityKeyStore: identityStore,
    );
    await builder.processPreKeyBundle(remoteAddress, bundle);
  }

  /// Cifra uma mensagem para um contato remoto.
  Future<Uint8List> encrypt(String remoteId, String plaintext) async {
    final remoteAddress = ProtocolAddress(name: remoteId, deviceId: 1);
    final cipher = SessionCipher(
      localAddress: localAddress,
      sessionStore: sessionStore,
      identityKeyStore: identityStore,
      preKeyStore: preKeyStore,
      signedPreKeyStore: signedPreKeyStore,
      kyberPreKeyStore: kyberPreKeyStore,
    );
    final ciphertext = await cipher.encrypt(
      remoteAddress,
      Uint8List.fromList(utf8.encode(plaintext)),
    );
    return ciphertext.serialize();
  }

  /// Decifra uma mensagem recebida.
  Future<String> decrypt(String remoteId, Uint8List ciphertextBytes) async {
    final remoteAddress = ProtocolAddress(name: remoteId, deviceId: 1);
    final cipher = SessionCipher(
      localAddress: localAddress,
      sessionStore: sessionStore,
      identityKeyStore: identityStore,
      preKeyStore: preKeyStore,
      signedPreKeyStore: signedPreKeyStore,
      kyberPreKeyStore: kyberPreKeyStore,
    );
    final plaintext = await cipher.decrypt(remoteAddress, ciphertextBytes);
    return utf8.decode(plaintext);
  }
}
