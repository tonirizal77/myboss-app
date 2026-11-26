import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads translations synchronously so every test has them on the first frame.
class _FileLoader extends AssetLoader {
  const _FileLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

/// No avatars - the picker is not what these tests are about.
class _NoAvatars implements ProfileRepo {
  @override
  ResultFuture<AvatarListModel> getAvatars() async =>
      const Right(AvatarListModel());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester tester) async {
  getIt.registerLazySingleton(() => GetAvatarsUc(_NoAvatars()));
  addTearDown(getIt.reset);

  final profile = ProfileBloc();
  addTearDown(profile.close);
  getIt.registerSingleton(profile);

  await tester.pumpWidget(
    EasyLocalization(
      assetLoader: const _FileLoader(),
      supportedLocales: const [Locale('en')],
      fallbackLocale: const Locale('en'),
      path: 'assets/translations',
      useOnlyLangCode: true,
      child: Builder(
        builder: (context) => BlocProvider.value(
          value: profile,
          child: MaterialApp(
            theme: MyBossTheme.dark,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const Scaffold(
              body: SingleChildScrollView(child: FormRegister()),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

MyBossButton _submitButton(WidgetTester tester) => tester.widget<MyBossButton>(
  find.widgetWithText(MyBossButton, 'Sign me in'),
);

Finder _field(String label) => find.descendant(
  of: find.widgetWithText(MyBossTextField, label),
  matching: find.byType(TextField),
);

/// The phone input is the only TextField outside a MyBossTextField.
Finder get _phoneField => find.descendant(
  of: find.byType(NormalPhoneField),
  matching: find.byType(TextField),
);

Future<void> _fillNameAndEmail(WidgetTester tester, {String? email}) async {
  await tester.enterText(_field('Name'), 'Rangga');
  await tester.enterText(_field('Email'), email ?? 'rangga@gmail.com');
  await tester.pump();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(
        Directory.systemTemp.createTempSync('register').path,
      ),
    );
  });

  testWidgets('fields follow the design: name, email + helper, phone', (
    tester,
  ) async {
    await _pump(tester);

    final name = tester.getTopLeft(find.text('Name')).dy;
    final email = tester.getTopLeft(find.text('Email')).dy;
    final phone = tester.getTopLeft(find.text('Phone number')).dy;
    expect(name, lessThan(email));
    expect(email, lessThan(phone));

    expect(find.text('It will be used to log in'), findsOneWidget);
    expect(_submitButton(tester).onPressed, isNull);
  });

  testWidgets('an empty phone is allowed', (tester) async {
    await _pump(tester);
    await _fillNameAndEmail(tester);

    expect(_submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('an invalid email keeps the button disabled', (tester) async {
    await _pump(tester);
    await _fillNameAndEmail(tester, email: 'rangga@');

    expect(find.text('It will be used to log in'), findsNothing);
    expect(_submitButton(tester).onPressed, isNull);
  });

  testWidgets('a filled but invalid phone disables the button', (
    tester,
  ) async {
    await _pump(tester);
    await _fillNameAndEmail(tester);

    await tester.enterText(_phoneField, '81');
    await tester.pumpAndSettle();
    expect(_submitButton(tester).onPressed, isNull);

    await tester.enterText(_phoneField, '81234567890');
    await tester.pumpAndSettle();
    expect(_submitButton(tester).onPressed, isNotNull);

    await tester.enterText(_phoneField, '');
    await tester.pumpAndSettle();
    expect(_submitButton(tester).onPressed, isNotNull);
  });
}
