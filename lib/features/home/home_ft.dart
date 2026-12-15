import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

export 'data/datas.dart';
export 'domain/domains.dart';
export 'presenter/presenters.dart';

/// Manage Features
/// for [Injector] and [Provider]
class HomeFt {
  const HomeFt();

  /// Setup Injector
  static Future<void> injectors() async {
    /// 1. Setup Bloc
    // getIt.registerLazySingleton(() => ???Bloc());

    /// 2. Setup Cubit
    getIt.registerLazySingleton(() => GuestHomeCubit());
    getIt.registerLazySingleton(() => PopularProductsCubit());

    /// 3. Setup Repository
    ///
    getIt.registerLazySingleton<GuestHomeRepo>(
      () => GuestHomeRepoImpl(source: getIt()),
    );
    // Popular products: `/catalog/lists` + `is_popular` (mock or API via
    // ProductRemote, registered by ProductFt).
    getIt.registerLazySingleton<PopularProductsRepo>(
      () => PopularProductsRepoImpl(remote: getIt()),
    );

    /// 4. Setup Datasource
    ///
    // TODO(backend): api -> GuestHomeRemote once the endpoint exists.
    getIt.registerLazySingleton<GuestHomeSource>(
      () => ServerAccess.pick<GuestHomeSource>(
        mock: () => const GuestHomeStatic(),
        api: () => const GuestHomeStatic(),
      ),
    );

    /// 5. Setup Usecase
    ///
    getIt.registerLazySingleton(() => GetGuestHomeUc(getIt()));
    getIt.registerLazySingleton(() => GetPopularProductsUc(getIt()));
    getIt.registerLazySingleton(() => GetLatestProductsUc(getIt()));
    getIt.registerLazySingleton(() => GetCatalogStatsUc(getIt()));

    /// 6. Setup Control / Flow
    ///  - 1. [xxx]Flow (mode static) -> UsecaseFunc

    /// 7. Setup Provider
    ///
    BlocProviderInjectors.add([
      BlocProvider<GuestHomeCubit>(create: (_) => getIt<GuestHomeCubit>()),
      BlocProvider<PopularProductsCubit>(
        create: (_) => getIt<PopularProductsCubit>(),
      ),
    ]);
  }
}
