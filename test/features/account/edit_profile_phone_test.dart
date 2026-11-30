import 'dart:io';

import 'package:dartz/dartz.dart' show Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

/// `PUT /profile/update` answering with the old phone, as the server may.
class _StaleRepo implements ProfileRepo {
  DataMap? sent;

  @override
  ResultFuture<ProfileModel> updateProfile({required DataMap param}) async {
    sent = param;
    return Right(const ProfileModel(phone: '+62811'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('nationalNumber', () {
    test('strips the +62 / 62 / 0 prefix', () {
      for (final phone in ['+6285729414141', '6285729414141', '085729414141']) {
        expect(ProfileEditFlows.nationalNumber(phone), '85729414141');
      }
      expect(ProfileEditFlows.nationalNumber(''), '');
    });
  });

  group('Save on Edit Profile (PRD-021)', () {
    late _StaleRepo repo;
    late ProfileBloc bloc;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      HydratedBloc.storage = await HydratedStorage.build(
        storageDirectory: HydratedStorageDirectory(
          Directory.systemTemp.createTempSync('edit_profile_phone').path,
        ),
      );
    });

    setUp(() async {
      repo = _StaleRepo();
      getIt.registerSingleton<UpdateProfileUc>(UpdateProfileUc(repo));
      bloc = ProfileBloc()
        ..add(
          const ProfileEvent.updateProfilePhoneOrEmail({
            'data': {'phone': '+62811'},
          }),
        );
      await bloc.stream.first;
    });

    tearDown(() async {
      await bloc.close();
      await getIt.reset();
    });

    Future<ProfileState> save(DataMap param) {
      bloc.add(ProfileEvent.updateProfile(param));
      return bloc.stream.firstWhere(
        (s) => s.statusUpdateProfile == Status.success,
      );
    }

    test('phone only: changePhone action, keeps the sent number', () async {
      final state = await save({'name': '', 'avatar_id': 0, 'phone': '+62812'});

      expect(repo.sent?['phone'], '+62812');
      expect(state.action, EditProfileAction.changePhone);
      expect(state.profile.phone, '+62812');
    });

    test('name changed too: changeProfile action', () async {
      final state = await save({
        'name': 'Rangga',
        'avatar_id': 0,
        'phone': '+62812',
      });

      expect(state.action, EditProfileAction.changeProfile);
      expect(state.profile.phone, '+62812');
    });

    test('same phone, nothing else: changeProfile action', () async {
      final state = await save({'name': '', 'avatar_id': 0, 'phone': '+62811'});

      expect(state.action, EditProfileAction.changeProfile);
    });
  });
}
