abstract class AssetImages {
  AssetImages._();

  static const _path = "assets/images";
  static const logo = "$_path/logo.png";

  /// The brand mark without its tile, on a transparent ground.
  static const logoMark = "$_path/logo_mark.png";

  /// The shop with its rising-sales badge, without a tile, on a transparent ground: the sign-in
  /// page's hero card.
  static const loginShop = "$_path/login_shop.png";

  /// The wordmark and tagline without the mark, on a transparent ground.
  static const logoWordmark = "$_path/logo_wordmark.svg";

  /// The full lockup, mark over wordmark and tagline, on a transparent ground.
  static const logoLockup = "$_path/logo_lockup.svg";

  /// The Samuda Spec-Chem Limited company logo, shown at the foot of the sign-in page.
  static const specChemLogo = "$_path/spec_chem_logo.png";

  /// The Genweb2 logo, the app's developer, in the sign-in page's "Powered by" credit.
  static const genweb2Logo = "$_path/genweb2_logo.svg";
}
