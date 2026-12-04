import 'package:drift/drift.dart';
import '../storage/database.dart';

class MessageService {
  final AppDatabase db;

  MessageService(this.db);

  Future<void> saveMessage({
    required String remoteId,
    required String content,
    required bool isOutgoing,
    int ttlSeconds = 0,
  }) async {
    await db.into(db.messages).insert(
      MessagesCompanion.insert(
        remoteId: remoteId,
        content: content,
        isOutgoing: isOutgoing,
        isEphemeral: Value(ttlSeconds > 0),
        ttlSeconds: Value(ttlSeconds),
      ),
    );
  }

  Future<List<Message>> getMessages(String remoteId) async {
    return (db.select(db.messages)
          ..where((m) => m.remoteId.equals(remoteId))
          ..orderBy([(m) => OrderingTerm.desc(m.timestamp)]))
        .get();
  }

  Future<int> purgeExpired() async {
    final now = DateTime.now();
    final expired = await (db.select(db.messages)
          ..where((m) => m.ttlSeconds.isBiggerThanValue(0)))
        .get();

    int deleted = 0;
    for (final msg in expired) {
      final expireAt = msg.timestamp.add(Duration(seconds: msg.ttlSeconds));
      if (now.isAfter(expireAt)) {
        await (db.delete(db.messages)..where((m) => m.id.equals(msg.id))).go();
        deleted++;
      }
    }
    return deleted;
  }
}
