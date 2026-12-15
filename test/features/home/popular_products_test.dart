import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myboss_app/core_feat/core_feat.dart';
import 'package:myboss_app/features/features.dart';

/// Answers per branch; a branch listed in [hold] waits until completed.
class _FakeRemote implements ProductRemote {
  final queries = <CatalogQuery>[];
  final hold = <String, Completer<void>>{};
  bool fail = false;

  /// `/catalog/group/lists` fails (the product total still answers).
  bool failGroups = false;

  /// Branches without any `is_popular` product; their unfiltered list is
  /// [catalogIds] (server order, not by id).
  final noPopular = <String>{};
  List<int> catalogIds = const [];

  /// Holds the newest-products request (fallback) until completed.
  Completer<void>? holdLatest;

  @override
  ResultFuture<CatalogListModel> getProducts(CatalogQuery query) async {
    queries.add(query);
    await hold[query.storeDomain]?.future;
    if (query.perPage == PopularProductsRepoImpl.latestScan) {
      await holdLatest?.future;
    }
    if (fail) return Left(Failures(error: Error(message: 'offline')));

    if (noPopular.contains(query.storeDomain)) {
      final ids = query.popular ? const <int>[] : catalogIds;
      return Right(
        CatalogListModel(
          meta: CatalogMeta(total: ids.length),
          data: [
            for (final id in ids.take(query.perPage))
              CatalogItem(id: id, name: 'P$id', productGroupName: 'Audio'),
          ],
        ),
      );
    }

    return Right(
      CatalogListModel(
        // Catalog total of the branch, e.g. 42 rows over every page.
        meta: CatalogMeta(total: query.storeDomain == 'jogja' ? 42 : 7),
        data: [
          CatalogItem(
            id: 1,
            name: 'Popular ${query.storeDomain}',
            photoMd: 'https://example.test/p.png',
            productGroupName: 'Audio',
          ),
        ],
      ),
    );
  }

  @override
  ResultFuture<CatalogGroupsModel> getGroups(CatalogQuery query) async {
    await hold[query.storeDomain]?.future;
    if (fail || failGroups) {
      return Left(Failures(error: Error(message: 'offline')));
    }
    return Right(
      CatalogGroupsModel(
        meta: CatalogMeta(total: query.storeDomain == 'jogja' ? 9 : 3),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeRemote remote;

  setUp(() {
    remote = _FakeRemote();
    getIt.registerSingleton<ProductRemote>(remote);
    getIt.registerLazySingleton<PopularProductsRepo>(
      () => PopularProductsRepoImpl(remote: getIt()),
    );
    getIt.registerLazySingleton(() => GetPopularProductsUc(getIt()));
    getIt.registerLazySingleton(() => GetLatestProductsUc(getIt()));
    getIt.registerLazySingleton(() => GetCatalogStatsUc(getIt()));
  });
  tearDown(() => getIt.reset());

  group('latest products fallback (PRD-022)', () {
    test('repo picks the highest ids, at most limit cards', () async {
      remote.noPopular.add('prod');
      remote.catalogIds = [5, 12, 3, 40, 7, 1, 25, 9, 30, 2, 18];

      final latest = (await getIt<PopularProductsRepo>().getLatest(
        'prod',
      )).getOrElse(() => throw StateError('failed'));

      expect(remote.queries.single.popular, isFalse);
      expect(remote.queries.single.perPage, PopularProductsRepoImpl.latestScan);
      expect(latest.map((p) => p.productId), [
        '40', '30', '25', '18', '12', '9', '7', '5', //
      ]);
    });

    test('cubit shows the newest when the branch has no popular', () async {
      remote.noPopular.add('prod');
      remote.catalogIds = [3, 8, 1];
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);

      await cubit.load('prod');

      expect(cubit.state.status, Status.success);
      expect(cubit.state.kind, HomeProductsKind.latest);
      expect(cubit.state.items.map((p) => p.productId), ['8', '3', '1']);
    });

    test('cubit keeps popular products without a fallback request', () async {
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);

      await cubit.load('jogja');

      expect(cubit.state.kind, HomeProductsKind.popular);
      // Popular + totals only.
      expect(remote.queries.where((q) => q.perPage == 100), isEmpty);
    });

    test('a failing popular request asks for nothing else', () async {
      remote.fail = true;
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);

      await cubit.load('jogja');

      expect(cubit.state.status, Status.failed);
      expect(remote.queries.where((q) => q.perPage == 100), isEmpty);
    });

    test('a branch picked during the fallback drops it', () async {
      remote.noPopular.add('prod');
      remote.catalogIds = [3, 8];
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);

      remote.holdLatest = Completer();

      final slow = cubit.load('prod');
      // Wait until the fallback request is out, then switch branch.
      while (!remote.queries.any((q) => q.perPage == 100)) {
        await Future<void>.delayed(Duration.zero);
      }
      await cubit.load('jogja');
      remote.holdLatest!.complete();
      await slow;

      expect(cubit.state.storeDomain, 'jogja');
      expect(cubit.state.kind, HomeProductsKind.popular);
      expect(cubit.state.items.single.name, 'Popular jogja');
    });
  });

  test('CatalogQuery.popular sends is_popular = 1 after the other filters', () {
    const query = CatalogQuery(brandId: '7', popular: true);

    expect(query.filters, {
      'search[0][search_column]': 'brand_id',
      'search[0][search_text]': '7',
      'search[0][search_condition]': '=',
      'search[1][search_column]': 'is_popular',
      'search[1][search_text]': '1',
      'search[1][search_condition]': '=',
    });
    expect(const CatalogQuery().filters, isEmpty);
  });

  test(
    'repo asks the branch for popular products and maps the cards',
    () async {
      final result = await getIt<PopularProductsRepo>().getPopular('jogja');

      expect(remote.queries.single.storeDomain, 'jogja');
      expect(remote.queries.single.popular, isTrue);
      expect(remote.queries.single.perPage, PopularProductsRepoImpl.limit);
      expect(result.getOrElse(() => const []), const [
        CatalogPreview(
          name: 'Popular jogja',
          category: 'Audio',
          image: 'https://example.test/p.png',
          // Opens /catalog/show/1 when tapped.
          productId: '1',
        ),
      ]);
    },
  );

  test(
    'cubit drops the answer of a branch that is no longer selected',
    () async {
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);
      remote.hold['old'] = Completer();

      final slow = cubit.load('old');
      await cubit.load('new');
      remote.hold['old']!.complete();
      await slow;

      expect(cubit.state.storeDomain, 'new');
      expect(cubit.state.items.single.name, 'Popular new');
    },
  );

  test('cubit clears the previous branch and keeps items on failure', () async {
    final cubit = PopularProductsCubit();
    addTearDown(cubit.close);

    await cubit.load('a');
    remote.fail = true;
    await cubit.load('a');
    expect(cubit.state.status, Status.failed);
    expect(cubit.state.items, isNotEmpty);

    remote.hold['b'] = Completer();
    final next = cubit.load('b');
    expect(cubit.state.items, isEmpty);
    remote.hold['b']!.complete();
    await next;
  });

  group('catalog totals (Home copy)', () {
    test(
      'products = meta.total of /catalog/lists, categories = groups',
      () async {
        final stats = (await getIt<PopularProductsRepo>().getStats(
          'jogja',
        )).getOrElse(() => throw StateError('failed'));

        expect(stats, const CatalogStats(products: 42, categories: 9));
        // One row is enough for meta.total.
        expect(remote.queries.single.perPage, 1);
        expect(remote.queries.single.popular, isFalse);
        expect(remote.queries.single.storeDomain, 'jogja');
      },
    );

    test('one request failing keeps the other total', () async {
      remote.failGroups = true;
      final stats = (await getIt<PopularProductsRepo>().getStats(
        'jogja',
      )).getOrElse(() => throw StateError('failed'));

      expect(stats, const CatalogStats(products: 42));
    });

    test('cubit loads them per branch, never mixing branches', () async {
      final cubit = PopularProductsCubit();
      addTearDown(cubit.close);

      await cubit.load('jogja');
      expect(
        cubit.state.stats,
        const CatalogStats(products: 42, categories: 9),
      );

      remote.hold['solo'] = Completer();
      final next = cubit.load('solo');
      // Another branch: the previous totals are gone at once.
      expect(cubit.state.stats, const CatalogStats());
      remote.hold['solo']!.complete();
      await next;
      expect(cubit.state.stats, const CatalogStats(products: 7, categories: 3));
    });
  });
}
