import 'package:flutter_test/flutter_test.dart';
import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

void main() {
  const phone = '+628123456789';
  const email = 'a@b.com';

  test('every flow sends the OTP to the account email (PRD-018)', () {
    for (final page in [
      FromPage.login,
      FromPage.register,
      FromPage.changeNumber,
      FromPage.changeNewNumber,
      FromPage.changeEmail,
      FromPage.deleteAccount,
    ]) {
      final data = VerifyModel(
        fromPage: page,
        phone: phone,
        newPhone: '+62811',
        email: email,
      );
      expect(data.channel, VerifyChannel.email, reason: '$page');
      expect(data.isEmailChannel, isTrue, reason: '$page');
      expect(data.otpTarget, email, reason: '$page');
    }
  });

  test('new email targets newEmail', () {
    const next = VerifyModel(
      fromPage: FromPage.changeNewEmail,
      email: email,
      newEmail: 'new@b.com',
    );
    expect(next.channel, VerifyChannel.email);
    expect(next.otpTarget, 'new@b.com');
  });

  group('sign-up body', () {
    test('leaves out an empty phone', () {
      const register = RegistrationModel(name: 'Rangga', email: email);
      final body = register.signUpBody('1234');

      expect(body.containsKey('phone'), isFalse);
      expect(body['email'], email);
      expect(body['otp_code'], '1234');
    });

    test('keeps a filled phone', () {
      const register = RegistrationModel(
        name: 'Rangga',
        email: email,
        phone: phone,
      );
      expect(register.signUpBody('1234')['phone'], phone);
    });
  });
}
