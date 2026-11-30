part of '../pages.dart';

/// Edit profile (Figma `Edit Profile`): avatar picker, name, phone (edited
/// in place, no OTP - PRD-021) and email (changed through OTP), with
/// Cancel / Save at the bottom.
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      backgroundColor: MyBossColors.surfaceContainerLow,
      appBarCustom: MyBossHeader(
        title: LocaleKeys.edit_profile_title.tr(),
        onClose: () => context.pop(),
      ),
      padding: EdgeInsets.zero,
      alignment: Alignment.topCenter,
      maxWidth: 640,
      useScrollView: true,
      useSafeArea: true,
      body: BlocConsumer<ProfileBloc, ProfileState>(
        // Only on a Save status change: the page stays open after a
        // phone-only save, and typing must not replay the message.
        listenWhen: (previous, current) =>
            previous.statusUpdateProfile != current.statusUpdateProfile &&
            (current.action == EditProfileAction.changeProfile ||
                current.action == EditProfileAction.changePhone),
        listener: (context, state) async {
          if (state.statusUpdateProfile == Status.loading) {
            getIt<LoadingHelper>().turnOnLoading();
          } else {
            getIt<LoadingHelper>().turnOffLoading();
            if (state.statusUpdateProfile == Status.failed) {
              await getIt<FlushbarHelper>().showErrorFlushbar(
                context: context,
                message: state.errorMessage,
              );
            } else if (state.action == EditProfileAction.changePhone) {
              // Figma `Phone Number Updated`: toast, stay on Edit Profile
              // with the keyboard closed.
              FocusManager.instance.primaryFocus?.unfocus();
              MyBossToast.success(
                context,
                LocaleKeys.edit_profile_phone_updated.tr(),
              );
            } else {
              await getIt<FlushbarHelper>()
                  .showNormalFlushbar(
                    context: context,
                    message: LocaleKeys.edit_profile_success.tr(),
                  )
                  .whenComplete(() => context.pop());
            }
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.only(top: 72, bottom: 24),
            child: Column(
              children: [
                /// Avatars
                AvatarWidget(
                  onTap: (avatar) =>
                      ProfileEditFlows.updateAvatar(context, avatar),
                ),

                const SizedBox(height: 16),

                /// Form
                const FormProfile(),
              ],
            ),
          );
        },
      ),
      bottomNav: Container(
        color: MyBossColors.surface,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: MyBossButton(
                  label: LocaleKeys.button_batal.tr(),
                  role: MyBossButtonRole.secondary,
                  size: MyBossButtonSize.large,
                  expand: true,
                  onPressed: () => context.pop(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                // Disabled while the typed phone is invalid.
                child: BlocSelector<ProfileBloc, ProfileState, bool>(
                  selector: (state) => state.profileEdit.isPhoneValid,
                  builder: (context, isPhoneValid) => MyBossButton(
                    label: LocaleKeys.button_simpan.tr(),
                    size: MyBossButtonSize.large,
                    expand: true,
                    onPressed: isPhoneValid
                        ? () => ProfileEditFlows.save(context)
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
