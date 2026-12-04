import 'dart:convert';
import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';

class IdentityManager {
  IdentityKeyPair? _identityKeyPair;
  int? _registrationId;
  SignedPreKeyRecord? _signedPreKey;

  Future<void> initialize() async {
    _identityKeyPair = IdentityKeyPair.generate();
    _registrationId = generateRegistrationId(false);
    _signedPreKey = generateSignedPreKey(_identityKeyPair!, 1);
  }

  IdentityKeyPair get identityKeyPair {
    if (_identityKeyPair == null) throw StateError('Não inicializado');
    return _identityKeyPair!;
  }

  int get registrationId => _registrationId ?? 0;

  /// Gera um link de convite com o PreKeyBundle serializado em base64 (JSON).
  String createInviteLink() {
    final identityPub = identityKeyPair.publicKey.serialize();
    final signedPub = _signedPreKey!.publicKey.serialize();
    final signature = _signedPreKey!.signature;

    final payload = {
      'regId': registrationId,
      'identity': base64Encode(identityPub),
      'signedPreKeyId': 1,
      'signedPreKey': base64Encode(signedPub),
      'signature': base64Encode(signature),
    };

    final json = jsonEncode(payload);
    return 'veilchat://invite?data=${Uri.encodeComponent(json)}';
  }
}
