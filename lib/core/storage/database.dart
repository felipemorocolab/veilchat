import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

/// Banco local cifrado (em produção usar SQLCipher via drift).
/// Armazena apenas metadados locais e mensagens cifradas.
@DriftDatabase(tables: [Contacts, Messages])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> close() => super.close();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'veilchat.sqlite'));
    return NativeDatabase(file);
  });
}

class Contacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().unique()();
  TextColumn get displayName => text().nullable()();
  BlobColumn get identityKey => blob()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Messages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text()();
  TextColumn get content => text()(); // ciphertext ou plaintext local
  BoolColumn get isOutgoing => boolean()();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isEphemeral => boolean().withDefault(const Constant(true))();
}
