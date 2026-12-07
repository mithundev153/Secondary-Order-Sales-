import 'package:secondary_sales/env.dart';

enum Environment {
  production,

  /// Development server pointed at the production database.
  developmentProd,

  /// UAT server, for user acceptance testing before a production release.
  uat,

  /// QA server, for internal testing.
  qa,

  /// Development server pointed at a development database. For internal
  development,

  /// Backend running on the developer's own machine. From an Android emulator use
  /// `http://10.0.2.2:<port>`; from a physical device use the machine's LAN IP.
  local,
}

class EnvironmentConfig {
  static late Environment environment;

  /// Initialize the environment at app startup
  static void init(Environment env) {
    environment = env;
  }

  /// Returns base URL based on the environment
  static String get baseUrl {
    switch (environment) {
      case Environment.production:
        return Env.apiUrlProduction;
      case Environment.developmentProd:
        return Env.apiUrlDevProd;
      case Environment.uat:
        return Env.apiUrlUat;
      case Environment.qa:
        return Env.apiUrlQa;
      case Environment.development:
        return Env.apiUrlDev;
      case Environment.local:
        return Env.apiUrlLocal;
    }
  }

  /// The Socket.IO server: `SOCKET_URL` when given, else the API's own host.
  static String get socketUrl => Env.socketUrl.isNotEmpty ? Env.socketUrl : baseUrl;

  static String get socketPath => Env.socketPath;

  static bool get isProd => environment == Environment.production;

  /// Testers can keep several accounts signed in and switch between them. Never in production,
  /// where no session is saved beyond the signed-in one.
  static bool get allowsAccountSwitching => !isProd;
}
