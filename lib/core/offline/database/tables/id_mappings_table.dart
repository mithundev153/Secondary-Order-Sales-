import 'package:drift/drift.dart';

/// A record made offline has only the uuid the phone gave it. Once its create reaches the server,
/// the server's id is kept here, so the changes queued after it (an update, a delete, a child
/// record) can be sent with the real id.
@DataClassName('IdMapping')
class IdMappings extends Table {
  TextColumn get localId => text()();

  TextColumn get entity => text()();

  TextColumn get serverId => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {localId};
}
