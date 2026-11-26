part of '../widgets.dart';

/// Sign in form (Figma `sign in`): one email field, the login button and a
/// link to register. The OTP is always sent to the email (PRD-018).
class FormLogin extends StatefulWidget {
  const FormLogin({super.key});

  @override
  State<FormLogin> createState() => _FormLoginState();
}

class _FormLoginState extends State<FormLogin> {
  final _email = TextEditingController();

  bool _isValid = false;
  bool _emailTouched = false;

  /// Only show the email error once the user typed something.
  String? get _emailError =>
      _emailTouched && !_isValid && _email.text.isNotEmpty
      ? LocaleKeys.auth_invalid_email.tr()
      : null;

  void _onEmailChanged(String value) {
    setState(() {
      _emailTouched = true;
      _isValid = value.trim().isValidEmail();
    });
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    /// Initial data to state
    VerifyFlows.verifyLogin(
      context,
      email: _email.text.trim(),
      fromPage: FromPage.login,
    );

    /// Get OTP
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await VerifyFlows.getOtpCode(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        /// Email
        MyBossTextField(
          hint: LocaleKeys.auth_label_email.tr(),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          errorText: _emailError,
          onChanged: _onEmailChanged,
          onSubmitted: (_) {
            if (_isValid) _submit();
          },
          prefix: SvgPicture.asset(
            Assets.icInputMail,
            width: 22,
            height: 22,
            colorFilter: ColorFilter.mode(
              MyBossColors.onSurface,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(height: 32),

        /// Button Login
        MyBossButton(
          label: LocaleKeys.button_login.tr(),
          size: MyBossButtonSize.large,
          expand: true,
          onPressed: _isValid ? _submit : null,
        ),
        const SizedBox(height: 24),

        /// Button Register
        Visibility(
          visible: Responsive.isMobile(context),
          child: Center(
            child: MyBossButton(
              label: LocaleKeys.button_register.tr(),
              style: MyBossButtonStyle.text,
              onPressed: () => UserFlows.goToRegisterPage(context),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }
}
