part of 'app_shareds.dart';

/// Asset Collection (No Core Plugin)
/// === File Assets === ///
///
class Assets {
  /// === MyBoss (Figma) === ///
  static const String logoMyBoss = 'assets/icons/mybos/logo_myboss.png';
  static const String logoMyBossText =
      'assets/icons/mybos/logo_myboss_text.svg';

  /// Nav & UI icons (SVG, tint with ColorFilter)
  static const String icNavHome = 'assets/icons/mybos/ic_nav_home.svg';
  static const String icNavProduct = 'assets/icons/mybos/ic_nav_product.svg';
  static const String icNavPromo = 'assets/icons/mybos/ic_nav_promo.svg';
  static const String icNavAccount = 'assets/icons/mybos/ic_nav_account.svg';
  static const String icChevronDown = 'assets/icons/mybos/ic_chevron_down.svg';
  static const String icUser = 'assets/icons/mybos/ic_user.svg';
  static const String icArrowSquareRight =
      'assets/icons/mybos/ic_arrow_square_right.svg';

  /// Branch avatar fallback (when a branch has no image)
  static const String branchAvatar = 'assets/images/branch_avatar.png';

  /// Register / profile
  static const String icInputUser = 'assets/icons/mybos/ic_input_user.svg';
  static const String icInputMail = 'assets/icons/mybos/ic_input_mail.svg';
  static const String icClose = 'assets/icons/mybos/ic_close.svg';
  static const String avatarIndicator =
      'assets/icons/mybos/avatar_indicator.svg';

  /// Predefined avatars (Figma `Pixel * portrait`), used when the API sends none.
  static const List<String> avatarsMyBoss = [
    'assets/images/avatars/avatar_01.png',
    'assets/images/avatars/avatar_02.png',
    'assets/images/avatars/avatar_03.png',
    'assets/images/avatars/avatar_04.png',
    'assets/images/avatars/avatar_05.png',
    'assets/images/avatars/avatar_06.png',
    'assets/images/avatars/avatar_07.png',
    'assets/images/avatars/avatar_08.png',
    'assets/images/avatars/avatar_09.png',
    'assets/images/avatars/avatar_10.png',
  ];

  /// Brand logos (Home guest)
  static const String brandAdvan = 'assets/images/brands/brand_advan.png';
  static const String brandMaestro = 'assets/images/brands/brand_maestro.png';
  static const String brandminimo = 'assets/images/brands/brand_minimo.png';
  static const String brandOraimo = 'assets/images/brands/brand_oraimo.png';
  static const String brandrapatech = 'assets/images/brands/brand_rapatech.png';
  static const String brandUgreen = 'assets/images/brands/brand_ugreen2.png';

  /// Maskot or Avatar
  static const String icMaskot1 = 'assets/icons/mascot_1.png';

  /// Empty state illustrations (Figma 3D headset / ticket). Export them from
  /// Figma; until the files exist an icon is shown instead.
  static const String imgEmptyPoints = 'assets/images/empty_points.png';
  static const String imgEmptyVoucher = 'assets/images/empty_voucher.png';

  /// Svg Nav
  static const String svgHome = "assets/svg/svg_home.svg";
  static const String svgMenu = "assets/svg/svg_menu.svg";
  static const String svgStores = "assets/svg/svg_stores.svg";

  /// Verification
  static const String imgShieldKey = "assets/images/img_shield_key.png";
  static const String icWaBlack = "assets/icons/wa_black.png";
  static const String imgVerifyOtpEmail =
      "assets/images/img_verify_otp_email.png";
  static const String imgVerifyOtpWa = "assets/images/img_verify_otp_wa.png";

  /// Svg for Account Menu
  static const String menuSocial = "assets/icons/menu_social.png";
  static const String menuAboutUs = "assets/icons/menu_about_us.png";
  static const String menuTerms = "assets/icons/menu_terms.png";
  static const String menuContactUs = "assets/icons/menu_contact.png";

  /// Svg Contact Us
  static const String contactWa = "assets/icons/contact_wa.png";
  static const String contactEmail = "assets/icons/contact_gmail.png";
  static const String contactIG = "assets/icons/contact_instagram.png";
}
