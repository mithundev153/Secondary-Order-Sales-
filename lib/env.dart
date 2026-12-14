/// The API servers for each [Environment]. Override one at build time without touching code:
///
/// ```
/// flutter run --dart-define=API_URL_DEV=http://192.168.1.10:8070
/// ```
///
/// TODO: put the real production / UAT / QA URLs here (or keep them in dart-defines).
class Env {
  Env._();

  static const apiUrlProduction = String.fromEnvironment('API_URL_PROD', defaultValue: 'http://117.58.241.73:8070');
  static const apiUrlDevProd = String.fromEnvironment('API_URL_DEV_PROD', defaultValue: 'http://117.58.241.73:8070');
  static const apiUrlUat = String.fromEnvironment('API_URL_UAT', defaultValue: 'http://117.58.241.73:8070');
  static const apiUrlQa = String.fromEnvironment('API_URL_QA', defaultValue: 'http://117.58.241.73:8070');
  static const apiUrlDev = String.fromEnvironment('API_URL_DEV', defaultValue: 'http://117.58.241.73:8070');
  static const apiUrlLocal = String.fromEnvironment('API_URL_LOCAL', defaultValue: 'http://10.0.2.2:8070');

  /// Odoo: the database to sign in to, and the External API key (for reading data such as the
  /// user's phone, and later sales orders). Give them at build time — never write the key here,
  /// this file is in git:
  ///
  /// ```
  /// flutter run --dart-define-from-file=odoo.json
  /// ```
  ///
  /// Without ODOO_DB the app asks the server for its database and uses it when there is only one.
  static const odooApiKey = String.fromEnvironment('ODOO_API_KEY');

  /// The Odoo server, when it isn't the app's API server, e.g. `http://192.168.1.115:8060` (a server
  /// on the office network: the phone has to be on that network too).
  static const odooUrl = String.fromEnvironment('ODOO_URL');
  static const odooDb = String.fromEnvironment('ODOO_DB');

  /// The Socket.IO server. Empty: the same host as the API (`--dart-define=SOCKET_URL=http://…`).
  static const socketUrl = String.fromEnvironment('SOCKET_URL');

  /// The Socket.IO path on that server.
  static const socketPath = String.fromEnvironment('SOCKET_PATH', defaultValue: '/socket.io');
}
