import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Geração simples de Safety Number (estilo Signal).
/// Em produção usar a implementação oficial do libsignal.
class SafetyNumber {
  static String generate(String localIdentityB64, String remoteIdentityB64) {
    final local = base64Decode(localIdentityB64);
    final remote = base64Decode(remoteIdentityB64);
    final combined = [...local, ...remote];
    final hash = sha256.convert(combined);
    final digits = hash.bytes
        .map((b) => (b % 10).toString())
        .take(12)
        .join();
    // Formata em grupos de 5
    return '${digits.substring(0, 5)} ${digits.substring(5)}';
  }
}
