import 'package:uuid/uuid.dart';

/// Ids for records and changes made on the phone, before the server has given them one.
///
/// ```dart
/// final id = LocalId.create();                          // 'a3f1…' — keep it on the record
/// final path = ApiEndpoints.order(LocalId.ref(id));     // '/api/v1/orders/{{local:a3f1…}}'
/// ```
///
/// A queued change may point at a record that is itself still waiting to sync. [ref] marks that
/// spot; the sync engine fills in the server's id once the record's create has gone through.
abstract final class LocalId {
  static const _uuid = Uuid();

  static final _pattern = RegExp(r'\{\{local:([0-9a-fA-F-]{36})\}\}');

  /// A new random id (uuid v4).
  static String create() => _uuid.v4();

  /// A placeholder for [localId] in an endpoint or body: `{{local:<uuid>}}`.
  static String ref(String localId) => '{{local:$localId}}';

  /// The local ids [text] refers to.
  static Set<String> refsIn(String text) => _pattern.allMatches(text).map((m) => m.group(1)!).toSet();

  /// [text] with every placeholder swapped for the server id [serverIdOf] gives; a placeholder
  /// it has no id for is left as it is.
  static String fill(String text, String? Function(String localId) serverIdOf) =>
      text.replaceAllMapped(_pattern, (m) => serverIdOf(m.group(1)!) ?? m.group(0)!);

  /// Like [fill], for decoded JSON. A string that is only a placeholder becomes the id itself —
  /// a number when the server id is numeric — so `{"order_id": "{{local:…}}"}` is sent as
  /// `{"order_id": 42}`.
  static Object? fillJson(Object? json, String? Function(String localId) serverIdOf) {
    if (json is String) {
      final whole = _pattern.matchAsPrefix(json);
      if (whole != null && whole.end == json.length) {
        final id = serverIdOf(whole.group(1)!);
        if (id == null) return json;
        return int.tryParse(id) ?? id;
      }
      return fill(json, serverIdOf);
    }
    if (json is List) return [for (final item in json) fillJson(item, serverIdOf)];
    if (json is Map) return {for (final e in json.entries) e.key: fillJson(e.value, serverIdOf)};
    return json;
  }
}
