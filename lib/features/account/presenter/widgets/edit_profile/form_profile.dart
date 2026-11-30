part of '../widgets.dart';

class FormProfile extends StatefulWidget {
  const FormProfile({super.key});

  @override
  State<FormProfile> createState() => _FormProfileState();
}

class _FormProfileState extends State<FormProfile> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();

  final _fieldKeyPhone = GlobalKey<FormFieldState<dynamic>>();

  /// The account already has a phone: it can be changed but not cleared.
  late final bool _hasPhone;

  @override
  void initState() {
    super.initState();

    _name.text = ProfileEditFlows.formData.name;
    // Start with the full `+62…` number: IntlMobileField detects the country
    // from a leading `+` and strips the dial code itself. A bare national
    // number makes it fall back to the first country in its list
    // (Afghanistan +93) instead of `initialCountryCode`.
    final _national = ProfileEditFlows.nationalNumber(
      ProfileEditFlows.formData.phone,
    );
    _phone.text = _national.isEmpty ? '' : '+62$_national';
    _hasPhone = _national.isNotEmpty;
  }

  /// Phone edited in place (PRD-021) - Save sends it, no OTP.
  void _onPhone(String completeNumber) {
    final _isEmpty = _phone.text.trim().isEmpty;
    final _isValid = _isEmpty
        ? !_hasPhone
        : (_fieldKeyPhone.currentState?.validate() ?? false);

    ProfileEditFlows.updatePhone(
      context,
      phone: _isEmpty ? '' : completeNumber,
      isValid: _isValid,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VerifyBloc, VerifyState>(
      listenWhen: (previous, current) => current.action == ActionVerify.initial,
      listener: (context, state) {
        context.pushNamed(RouteNames.verificationProfilePage);
      },
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          // Email comes from the profile (read-only here, changed with OTP).
          final _maskedEmail = getIt<GeneralHelper>().maskEmail(
            state.profile.email,
            isMaskContact: AppSetting.isMaskContact.value,
          );
          if (_email.text != _maskedEmail) _email.text = _maskedEmail;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Name
                MyBossTextField(
                  label: LocaleKeys.label_name.tr(),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (val) => ProfileEditFlows.updateName(context, val),
                ),
                const SizedBox(height: 16),

                /// Phone number (edited in place, saved with Save, no OTP)
                NormalPhoneField(
                  formFieldKey: _fieldKeyPhone,
                  controller: _phone,
                  label: LocaleKeys.label_phone.tr(),
                  onChanged: (value) => _onPhone(value.completeNumber),
                  validator: (value) =>
                      _hasPhone && (value?.number.trim().isEmpty ?? true)
                      ? LocaleKeys.edit_profile_error_phone_required.tr()
                      : null,
                ),
                const SizedBox(height: 16),

                /// Email (changed with OTP)
                _readOnlyField(
                  label: LocaleKeys.edit_profile_email_label.tr(),
                  controller: _email,
                  onEdit: () {
                    VerifyFlows.verifyEditProfile(
                      context,
                      email: state.profile.email,
                      phone: state.profile.phone,
                      fromPage: FromPage.changeEmail,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _readOnlyField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onEdit,
  }) {
    return MyBossTextField(
      label: label,
      controller: controller,
      readOnly: true,
      fillColor: MyBossColors.surfaceContainerLow,
      onTap: onEdit,
      suffix: IconButton(
        onPressed: onEdit,
        icon: Icon(Icons.edit_outlined, size: 22, color: MyBossColors.primary),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }
}
