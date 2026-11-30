import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

class VerifyFlows {
  VerifyFlows._();

  static VerifyModel get verifyData => getIt<VerifyBloc>().state.verifyData;
  static VerifyState get state => getIt<VerifyBloc>().state;

  /// === Verify ===
  ///
  /// 1. Verify Initial Login
  ///
  /// Sign in with [email]; the OTP goes to that email (PRD-018).
  static void verifyLogin(
    BuildContext context, {
    required String email,
    required FromPage fromPage,
  }) {
    // - Verify Event Initial Data
    // - and then Goto Verifications Page with listener
    context.read<VerifyBloc>().add(
      VerifyEvent.initial(VerifyModel(email: email, fromPage: fromPage)),
    );
  }

  /// 2. Verify Initial Register - the OTP goes to `register.email`; the phone
  /// is optional.
  static void verifyRegister(
    BuildContext context, {
    required RegistrationModel register,
    required FromPage fromPage,
  }) {
    // - Verify Event Initial Data
    // - and then Goto Verifications Page with listener
    context.read<VerifyBloc>().add(
      VerifyEvent.initial(
        VerifyModel(
          phone: register.phone,
          email: register.email,
          register: register,
          fromPage: fromPage,
        ),
      ),
    );
  }

  /// 3. Verify Initial Edit Profile
  static void verifyEditProfile(
    BuildContext context, {
    required String phone,
    String? email,
    required FromPage fromPage,
  }) {
    // - Verify Event Initial Data
    // - and then Goto Verifications Page with listener
    context.read<VerifyBloc>().add(
      VerifyEvent.initial(
        VerifyModel(phone: phone, email: email ?? "", fromPage: fromPage),
      ),
    );
  }

  /// 4. Verify Initial New Phone
  static void verifyNewPhone(
    BuildContext context, {
    required String phone,
    required FromPage fromPage,
  }) {
    // - Verify Event Initial Data
    // - and then Goto Verifications Page with listener
    context.read<VerifyBloc>().add(
      VerifyEvent.initial(
        verifyData.copyWith(newPhone: phone, fromPage: fromPage),
      ),
    );
  }

  /// 4. Verify Initial New Phone
  static void verifyNewEmail(
    BuildContext context, {
    required String email,
    required FromPage fromPage,
  }) {
    // - Verify Event Initial Data
    // - and then Goto Verifications Page with listener
    context.read<VerifyBloc>().add(
      VerifyEvent.initial(
        verifyData.copyWith(newEmail: email, fromPage: fromPage),
      ),
    );
  }

  /// 5. Verify Initial Delete Account
  ///
  /// Menunggu sampai bloc benar-benar menerapkan data yang di-seed sebelum
  /// return - lihat race condition yang sama seperti dijelaskan di
  /// [updateDeleteAccountReason]. Pemanggilnya (mis.
  /// [AccountFlows.goToDeleteAccountVerifyPage]) langsung melanjutkan
  /// dengan [getOtpCode] setelah ini, yang membaca `verifyData.email`/
  /// `.fromPage` dari state bloc saat itu. OTP dikirim ke [email] (PRD-018).
  static Future<void> verifyDeleteAccount(
    BuildContext context, {
    required String email,
    String phone = '',
  }) async {
    final _bloc = context.read<VerifyBloc>();

    _bloc.add(
      VerifyEvent.initial(
        VerifyModel(
          email: email,
          phone: phone,
          fromPage: FromPage.deleteAccount,
        ),
      ),
    );

    await _bloc.stream.firstWhere(
      (s) =>
          s.verifyData.email == email &&
          s.verifyData.fromPage == FromPage.deleteAccount,
    );
  }

  /// Mengubah reason delete-account yang dipilih tanpa mereset sisa
  /// [verifyData] lainnya (phone, status OTP, dll) - dipanggil setiap kali
  /// user mengganti pilihan radio-nya di halaman reason+OTP.
  ///
  /// Menunggu sampai bloc benar-benar menerapkan perubahannya sebelum
  /// return - [VerifyBloc.add] cuma memasukkan event ke antrian, tidak
  /// meng-update [state] secara sinkron, jadi pemanggil yang langsung
  /// membaca `verifyData.reason` setelahnya (mis. [sendOtpCode]) kalau
  /// tidak begini masih akan melihat nilai lama dan mengirim `reason_id`
  /// yang basi/kosong ke server.
  static Future<void> updateDeleteAccountReason(
    BuildContext context,
    ReasonModel reason,
  ) async {
    final _bloc = context.read<VerifyBloc>();

    _bloc.add(VerifyEvent.initial(verifyData.copyWith(reason: reason)));

    await _bloc.stream.firstWhere(
      (s) => s.verifyData.reason.reasonId == reason.reasonId,
    );
  }

  /// === OTP ===
  ///
  /// Every OTP goes to the account email (PRD-018). For a phone change the
  /// backend sends the code of both steps to the email on file.
  // TODO(backend): confirm `type: email` on /profile/phone/* (PRD-018).
  static const String _otpChannel = 'email';

  /// `data.reset_token` returned by verifying the old phone/email; required
  /// to request the OTP for the new one.
  static String get _resetToken =>
      getIt<VerifyBloc>().state.result['data']?['reset_token']?.toString() ??
      "";

  /// Backend expects phones as `+62…`: strip spaces/dashes, add `+`.
  static String e164(String phone) {
    final _digits = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (_digits.isEmpty || _digits.startsWith('+')) return _digits;
    return '+$_digits';
  }

  ///
  /// 1. Get Otp
  static Future<void> getOtpCode(BuildContext context) async {
    // - Switch Body
    ParamOtp _param = ParamOtp(url: "", body: {});

    final _fromPage = verifyData.fromPage;

    if (_fromPage == FromPage.login) {
      // TODO(backend): confirm that sign-in accepts `email` (PRD-018).
      _param = ParamOtp(
        body: {'email': verifyData.email},
        url: Endpoints.signInSendCode,
      );
    } else if (_fromPage == FromPage.register) {
      // Body per Postman: {"email", "phone"}. The phone is optional
      // (PRD-018) and left out when empty, same as `signUpBody`.
      final _phone = e164(verifyData.register.phone);
      _param = ParamOtp(
        body: {
          'email': verifyData.email,
          if (_phone.isNotEmpty) 'phone': _phone,
        },
        url: Endpoints.signUpSendCode,
      );
    } else if (_fromPage == FromPage.changeNumber) {
      _param = ParamOtp(
        body: {'old_phone': e164(verifyData.phone), 'type': _otpChannel},
        url: Endpoints.changePhoneSendOtp,
      );
    } else if (_fromPage == FromPage.changeEmail) {
      _param = ParamOtp(
        body: {'old_email': verifyData.email},
        url: Endpoints.changeEmailSendOtp,
      );
    } else if (_fromPage == FromPage.changeNewNumber) {
      _param = ParamOtp(
        body: {
          'reset_token': _resetToken,
          'new_phone': e164(verifyData.newPhone),
          'type': _otpChannel,
        },
        url: Endpoints.changePhoneSendOtp,
      );
    } else if (_fromPage == FromPage.changeNewEmail) {
      _param = ParamOtp(
        body: {'reset_token': _resetToken, 'new_email': verifyData.newEmail},
        url: Endpoints.changeEmailSendOtp,
      );
    } else if (_fromPage == FromPage.deleteAccount) {
      // TODO(backend): confirm that delete/send-otp accepts `email` (PRD-018).
      _param = ParamOtp(
        body: {'email': verifyData.email},
        url: Endpoints.deleteAccountSendOtp,
      );
    }

    PrintHelper.printData("__param GetOtp: ${_param.toString()}");

    if (_fromPage == FromPage.changeNewNumber ||
        _fromPage == FromPage.changeNewEmail) {
      context.read<VerifyBloc>().add(VerifyEvent.getNewOtp(_param));
    } else {
      context.read<VerifyBloc>().add(VerifyEvent.getOtp(_param));
    }
  }

  /// 2. Send Otp
  static Future<void> sendOtpCode(BuildContext context, String otpCode) async {
    // - Switch Body
    ParamOtp _param = ParamOtp(url: "", body: {});
    final _fromPage = verifyData.fromPage;

    if (_fromPage == FromPage.login) {
      _param = ParamOtp(
        url: Endpoints.signIn,
        body: {'email': verifyData.email, 'otp_code': otpCode},
      );
    } else if (_fromPage == FromPage.register) {
      _param = ParamOtp(
        url: Endpoints.signUp,
        body: verifyData.register.signUpBody(otpCode),
      );
    } else if (_fromPage == FromPage.changeNumber) {
      _param = ParamOtp(
        url: Endpoints.changePhoneVerifyOtp,
        body: {
          'old_phone': e164(verifyData.phone),
          'type': _otpChannel,
          'token': otpCode,
        },
      );
    } else if (_fromPage == FromPage.changeEmail) {
      _param = ParamOtp(
        url: Endpoints.changeEmailVerifyOtp,
        body: {'old_email': verifyData.email, 'token': otpCode},
      );
    } else if (_fromPage == FromPage.changeNewNumber) {
      _param = ParamOtp(
        url: Endpoints.changePhoneVerifyOtp,
        body: {
          'new_phone': e164(verifyData.newPhone),
          'type': _otpChannel,
          'token': otpCode,
        },
      );
    } else if (_fromPage == FromPage.changeNewEmail) {
      _param = ParamOtp(
        url: Endpoints.changeEmailVerifyOtp,
        body: {'new_email': verifyData.newEmail, 'token': otpCode},
      );
    } else if (_fromPage == FromPage.deleteAccount) {
      _param = ParamOtp(
        url: Endpoints.deleteAccountVerifyOtp,
        body: {
          'otp_code': otpCode,
          'reason_id': verifyData.reason.reasonId,
          'reason_description': verifyData.reason.label,
        },
      );
    }

    context.read<VerifyBloc>().add(VerifyEvent.sendOtp(_param));
  }
}
