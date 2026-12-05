import 'dart:typed_data';
import 'package:drift/drift.dart';
import 'database.dart';

class PersistentSignalStores {
  final AppDatabase db;

  PersistentSignalStores(this.db);

  Future<void> saveSession(String remoteId, Uint8List serialized) async {
    await db.into(db.signalStores).insertOnConflictUpdate(
      SignalStoresCompanion.insert(
        remoteId: remoteId,
        data: serialized,
      ),
    );
  }

  Future<Map<String, Uint8List>> loadAllSessions() async {
    final rows = await db.select(db.signalStores).get();
    return {
      for (final row in rows) row.remoteId: row.data,
    };
  }
}
