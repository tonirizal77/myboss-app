import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

/// Channel the OTP is delivered through.
///
/// Since PRD-018 every OTP goes to email; [whatsapp] stays for compatibility.
enum VerifyChannel { whatsapp, email }

/// Which channel and which contact an OTP flow targets.
extension VerifyModelChannel on VerifyModel {
  /// Every flow (login, register, change phone/email, delete account) sends
  /// its OTP to email (PRD-018).
  VerifyChannel get channel => VerifyChannel.email;

  bool get isEmailChannel => channel == VerifyChannel.email;

  /// Raw (unmasked) email the OTP is sent to: the new email while changing
  /// it, otherwise the account (or typed) email - also for a phone change.
  String get otpTarget => switch (fromPage) {
    FromPage.changeNewEmail => newEmail,
    _ => email,
  };

  /// [otpTarget] masked according to the user's privacy setting.
  String get maskedOtpTarget => getIt<GeneralHelper>().maskEmail(
    otpTarget,
    isMaskContact: AppSetting.isMaskContact.value,
  );
}
