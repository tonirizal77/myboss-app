part of 'flows.dart';

class ProfileEditFlows {
  ProfileEditFlows._();

  static ProfileEditModel get formData =>
      getIt<ProfileBloc>().state.profileEdit;

  /// === LISTENERS === ///
  /// - Change Phone Listener
  static void changeVerifyListener(BuildContext context, ProfileState state) {
    /// 1. Goto Verification Page
    /// Goto Verification Page
    // if (state.action == EditProfileAction.changePhone ||
    //     state.action == EditProfileAction.changeEmail) {
    //   context.pushNamed(RouteNames.verificationProfilePage);
    // }

    /// 2. Goto Confirm OTP
    // if (state.event == UserLoginOtp) {
    //   if (state.isLoading) {
    //     getIt<LoadingHelper>().turnOnLoading();
    //   } else {
    //     getIt<LoadingHelper>().turnOffLoading();
    //     if (state.statusGetOtp == Status.success) {
    //       UserFlows.goToConfirmOtp(context);
    //     } else {
    //       getIt<FlushbarHelper>().showErrorFlushbar(
    //         context: context,
    //         message: state.errorMessage,
    //       );
    //     }
    //   }
    // }
  }

  /// === HANDLERS === ///
  static void initializeFormData(BuildContext context) {
    final _profile = context.read<ProfileBloc>().state.profile;

    PrintHelper.printWarning("__initialize FormData: ${_profile}");

    context.read<ProfileBloc>().add(
      ProfileEvent.initialFormField(
        ProfileEditModel(
          avatar: AvatarsModel(fimg: _profile.favatar, id: _profile.avatarId),
          name: _profile.name,
          phone: VerifyFlows.e164(_profile.phone),
        ),
      ),
    );
  }

  /// National part of a stored phone for the +62 phone field
  /// (`+6285…` / `6285…` / `085…` → `85…`).
  static String nationalNumber(String phone) {
    var _digits = phone.replaceAll(RegExp(r'\D'), '');
    if (_digits.startsWith('62')) _digits = _digits.substring(2);
    if (_digits.startsWith('0')) _digits = _digits.substring(1);
    return _digits;
  }

  static void updatePhone(
    BuildContext context, {
    required String phone,
    required bool isValid,
  }) {
    final _formData = formData.copyWith(phone: phone, isPhoneValid: isValid);
    if (_formData == formData) return;

    context.read<ProfileBloc>().add(ProfileEvent.updateFormField(_formData));
  }

  /// Save on Edit Profile (PRD-021): one `PUT /profile/update` with name,
  /// avatar and phone (`+62…`, left out when empty). No OTP for the phone.
  /// The Edit Profile listener then shows "Phone number updated!" and stays
  /// when only the phone changed, otherwise the success message + close.
  static Future<void> save(BuildContext context) async {
    final _form = formData;

    if (!_form.isPhoneValid) return;

    final _phone = VerifyFlows.e164(_form.phone);

    await updateProfile(context, {
      'name': _form.name,
      'avatar_id': _form.avatar.id,
      if (_phone.isNotEmpty) 'phone': _phone,
    });
  }

  static void updateAvatar(BuildContext context, AvatarsModel avatar) {
    /// Update Form
    final _formData = formData.copyWith(avatar: avatar);

    context.read<ProfileBloc>().add(ProfileEvent.updateFormField(_formData));
  }

  static void updateName(BuildContext context, String name) {
    /// Update Form
    final _formData = formData.copyWith(name: name);

    context.read<ProfileBloc>().add(ProfileEvent.updateFormField(_formData));
  }

  static FutureOr<void> updateProfile(
    BuildContext context,
    DataMap formData,
  ) async {
    /// Update Profile (avatar, name and phone)
    context.read<ProfileBloc>().add(ProfileEvent.updateProfile(formData));
  }

  /// - Goto Verification Page
  static void goToVerifyChangePage(
    BuildContext context, {
    required EditProfileAction action,
    String? phone,
    String? email,
  }) {
    /// Update State Only
    context.read<ProfileBloc>().add(
      ProfileEvent.updateDataVerify(action: action, phone: phone, email: email),
    );
  }

  /// -
}
