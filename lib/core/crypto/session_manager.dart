import 'dart:convert';
import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';
import '../storage/persistent_stores.dart';
import 'identity_manager.dart';

class SessionManager {
  late final ProtocolAddress localAddress;
  late final InMemorySessionStore sessionStore;
  late final InMemoryIdentityKeyStore identityStore;
  late final InMemoryPreKeyStore preKeyStore;
  late final InMemorySignedPreKeyStore signedPreKeyStore;
  late final InMemoryKyberPreKeyStore kyberPreKeyStore;

  final IdentityManager identityManager;
  final PersistentSignalStores? persistentStores;

  SessionManager(this.identityManager, {this.persistentStores});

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

    await _loadPersistedSessions();

    final preKeys = generatePreKeys(1, 10);
    for (final pk in preKeys) {
      await preKeyStore.storePreKey(pk.id, pk);
    }
    final signed = generateSignedPreKey(identity, 1);
    await signedPreKeyStore.storeSignedPreKey(signed.id, signed);
  }

  Future<void> _loadPersistedSessions() async {
    if (persistentStores == null) return;
    // Carrega sessões salvas anteriormente
    final sessions = await persistentStores!.loadAllSessions();
    for (final entry in sessions.entries) {
      try {
        final record = SessionRecord.fromSerialized(entry.value);
        await sessionStore.storeSession(
          ProtocolAddress(name: entry.key, deviceId: 1),
          record,
        );
      } catch (_) {
        // sessão inválida — ignora
      }
    }
  }

  Future<void> establishSession(String remoteId, PreKeyBundle bundle) async {
    final remoteAddress = ProtocolAddress(name: remoteId, deviceId: 1);
    final builder = SessionBuilder(
      localAddress: localAddress,
      sessionStore: sessionStore,
      identityKeyStore: identityStore,
    );
    await builder.processPreKeyBundle(remoteAddress, bundle);
    await _persistSession(remoteId);
  }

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
    await _persistSession(remoteId);
    return ciphertext.serialize();
  }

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
    await _persistSession(remoteId);
    return utf8.decode(plaintext);
  }

  Future<void> _persistSession(String remoteId) async {
    if (persistentStores == null) return;
    final record = await sessionStore.loadSession(
      ProtocolAddress(name: remoteId, deviceId: 1),
    );
    if (record != null) {
      await persistentStores!.saveSession(remoteId, record.serialize());
    }
  }
}
