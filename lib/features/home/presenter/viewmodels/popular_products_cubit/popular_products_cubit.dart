import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/home/home_ft.dart';

part 'popular_products_state.dart';

/// "Our Popular Products" (Home): products flagged `is_popular` by the
/// backend for the selected branch, plus the branch's catalog totals for the
/// Home copy ([CatalogStats]). Reloads per branch; the answer of a branch
/// that is no longer selected is dropped.
class PopularProductsCubit extends Cubit<PopularProductsState> {
  PopularProductsCubit() : super(const PopularProductsState());

  Future<void> load(String storeDomain) async {
    emit(
      state.copyWith(
        status: Status.loading,
        storeDomain: storeDomain,
        // Another branch: never show the previous branch's products or
        // totals.
        items: storeDomain == state.storeDomain ? null : const [],
        stats: storeDomain == state.storeDomain ? null : const CatalogStats(),
      ),
    );

    var (result, stats) = await (
      getIt<GetPopularProductsUc>().call(storeDomain),
      getIt<GetCatalogStatsUc>().call(storeDomain),
    ).wait;
    if (_isStale(storeDomain)) return;

    // No popular product yet (not a failure): newest products instead
    // (PRD-022).
    var kind = HomeProductsKind.popular;
    if (result.fold((_) => false, (items) => items.isEmpty)) {
      result = await getIt<GetLatestProductsUc>().call(storeDomain);
      if (_isStale(storeDomain)) return;
      kind = HomeProductsKind.latest;
    }

    // Totals failing keep the previous ones of this branch.
    final nextStats = stats.fold((_) => null, (s) => s);

    result.fold(
      (failure) =>
          emit(state.copyWith(status: Status.failed, stats: nextStats)),
      (items) => emit(
        state.copyWith(
          status: Status.success,
          items: items,
          kind: kind,
          stats: nextStats,
        ),
      ),
    );
  }

  /// Closed, or another branch was selected while loading.
  bool _isStale(String storeDomain) =>
      isClosed || state.storeDomain != storeDomain;
}
