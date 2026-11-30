part of '../domains.dart';

/// 1. Profile
abstract class ProfileRepo {
  const ProfileRepo();

  ResultFuture<ProfileModel> getProfile();

  ResultFuture<AvatarListModel> getAvatars();

  ResultFuture<ProfileModel> updateProfile({required DataMap param});

  ResultFuture<DataMap> changePhone({required String phone});

  ResultFuture<GenCodeModel> generateCode();
}

abstract class AccountRepo {
  const AccountRepo();

  ResultFuture<AboutUsModel> getAboutUs();

  ResultFuture<FaqModel> getFaq();

  ResultFuture<TncModel> getTnc();

  ResultFuture<ReasonsModel> getReasons();
}

/// Loyalty points of the member.
abstract class PointsRepo {
  const PointsRepo();

  ResultFuture<PointsSummary> getSummary();

  ResultFuture<PointHistoryPage> getHistory({int page = 1});

  ResultFuture<PointDetail> getDetail(int id);
}

/// The member's own vouchers (`/profile/discount-vouchers`).
abstract class MemberVoucherRepo {
  const MemberVoucherRepo();

  ResultFuture<MemberVoucherPage> getVouchers({
    required VoucherStatus status,
    int page = 1,
    String storeDomain = '',
  });
}
