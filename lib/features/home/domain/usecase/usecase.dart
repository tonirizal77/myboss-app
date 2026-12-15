part of '../domains.dart';

class GetGuestHomeUc extends Usecase<GuestHome> {
  final GuestHomeRepo _repository;

  GetGuestHomeUc(this._repository);

  @override
  ResultFuture<GuestHome> call() async {
    return await _repository.getGuestHome();
  }
}

/// Params: `url_id` of the selected branch.
class GetPopularProductsUc extends UsecaseParams<List<CatalogPreview>, String> {
  final PopularProductsRepo _repository;

  GetPopularProductsUc(this._repository);

  @override
  ResultFuture<List<CatalogPreview>> call(String storeDomain) =>
      _repository.getPopular(storeDomain);
}

/// Params: `url_id` of the selected branch. Newest products (fallback when
/// the branch has no popular product).
class GetLatestProductsUc extends UsecaseParams<List<CatalogPreview>, String> {
  final PopularProductsRepo _repository;

  GetLatestProductsUc(this._repository);

  @override
  ResultFuture<List<CatalogPreview>> call(String storeDomain) =>
      _repository.getLatest(storeDomain);
}

/// Product / category totals of a branch (Home copy).
class GetCatalogStatsUc extends UsecaseParams<CatalogStats, String> {
  final PopularProductsRepo _repository;

  GetCatalogStatsUc(this._repository);

  @override
  ResultFuture<CatalogStats> call(String storeDomain) =>
      _repository.getStats(storeDomain);
}
