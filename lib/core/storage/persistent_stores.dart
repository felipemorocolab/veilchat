import 'dart:typed_data';
import 'package:libsignal/libsignal.dart';
import '../storage/database.dart';

class PersistentSignalStores {
  final AppDatabase db;

  PersistentSignalStores(this.db);

  Future<void> saveSession(String remoteId, Uint8List serialized) async {
    await db.into(db.signalStores).insertOnConflictUpdate(
      SignalStoresCompanion.insert(
        key: 'session:$remoteId',
        value: serialized,
      ),
    );
  }

  Future<Uint8List?> loadSession(String remoteId) async {
    final row = await (db.select(db.signalStores)
          ..where((t) => t.key.equals('session:$remoteId')))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> saveIdentity(String key, Uint8List value) async {
    await db.into(db.signalStores).insertOnConflictUpdate(
      SignalStoresCompanion.insert(key: key, value: value),
    );
  }

  Future<Uint8List?> loadIdentity(String key) async {
    final row = await (db.select(db.signalStores)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }
}
