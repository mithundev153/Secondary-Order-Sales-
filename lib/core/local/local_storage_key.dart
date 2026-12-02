class LocalStorageKey {
  LocalStorageKey._();

  static const String accessToken = 'accessToken';
  static const String refreshToken = 'refreshToken';
  static const String accessExpiry = 'accessExpiry';
  static const String authUser = 'authUser';
  static const String rememberedUsername = 'rememberedUsername';
  static const String currentMarketId = 'currentMarketId';
  static const String lastKnownLocation = 'lastKnownLocation';
  static const String lastOutletAddress = 'lastOutletAddress';

  /// Ties the saved accounts in secure storage to this install of the app; see
  /// `SavedAccountLocalDataSourceImpl`.
  static const String savedAccountsInstallId = 'savedAccountsInstallId';
}
