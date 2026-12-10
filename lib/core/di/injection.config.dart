// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:get_it/get_it.dart' as _i174;
import 'package:image_picker/image_picker.dart' as _i183;
import 'package:injectable/injectable.dart' as _i526;

import '../../app/di/mock_module.dart' as _i53;
import '../../app/router/app_router.dart' as _i180;
import '../../features/article/data/datasources/article_remote_datasource.dart'
    as _i787;
import '../../features/article/data/repositories/article_repository_impl.dart'
    as _i473;
import '../../features/article/di/article_module.dart' as _i1030;
import '../../features/article/domain/repositories/article_repository.dart'
    as _i904;
import '../../features/article/domain/usecases/article_usecases.dart' as _i200;
import '../../features/article/presentation/bloc/article_detail/article_detail_cubit.dart'
    as _i830;
import '../../features/article/presentation/bloc/article_list/article_list_cubit.dart'
    as _i642;
import '../../features/auction/data/datasources/auction_datasource.dart'
    as _i595;
import '../../features/auction/data/datasources/auction_remote_datasource.dart'
    as _i605;
import '../../features/auction/data/repositories/auction_repository_impl.dart'
    as _i350;
import '../../features/auction/di/auction_module.dart' as _i271;
import '../../features/auction/domain/repositories/auction_repository.dart'
    as _i256;
import '../../features/auction/domain/usecases/get_auction_detail_usecase.dart'
    as _i1051;
import '../../features/auction/domain/usecases/get_auction_list_usecase.dart'
    as _i297;
import '../../features/auction/domain/usecases/get_auction_schedule_usecase.dart'
    as _i694;
import '../../features/auction/domain/usecases/get_auctions_by_category_usecase.dart'
    as _i687;
import '../../features/auction/domain/usecases/verify_npl_usecase.dart'
    as _i420;
import '../../features/auction/presentation/bloc/auction_detail/auction_detail_cubit.dart'
    as _i906;
import '../../features/auction/presentation/bloc/auction_list/auction_list_bloc.dart'
    as _i191;
import '../../features/auction/presentation/bloc/category/category_bloc.dart'
    as _i423;
import '../../features/auction/presentation/bloc/join_auction/join_auction_cubit.dart'
    as _i332;
import '../../features/auction/presentation/bloc/npl_verify/npl_verify_cubit.dart'
    as _i269;
import '../../features/auth/data/datasources/auth_local_datasource.dart'
    as _i992;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i161;
import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/di/auth_module.dart' as _i433;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i788;
import '../../features/auth/domain/usecases/auth/auth_usecase.dart' as _i370;
import '../../features/auth/domain/usecases/auth/forgot_password_usecase.dart'
    as _i911;
import '../../features/auth/domain/usecases/auth/get_cached_usecase.dart'
    as _i26;
import '../../features/auth/domain/usecases/auth/login_usecase.dart' as _i985;
import '../../features/auth/domain/usecases/auth/logout_usecase.dart' as _i726;
import '../../features/auth/domain/usecases/auth/otp_usecase.dart' as _i880;
import '../../features/auth/domain/usecases/auth/register_usecase.dart' as _i48;
import '../../features/auth/presentation/bloc/auth_cubit.dart' as _i52;
import '../../features/auth/presentation/bloc/forgot_password/forgot_password_cubit.dart'
    as _i951;
import '../../features/auth/presentation/bloc/login/login_bloc.dart' as _i208;
import '../../features/auth/presentation/bloc/otp/otp_bloc.dart' as _i75;
import '../../features/auth/presentation/bloc/register/register_bloc.dart'
    as _i210;
import '../../features/auth/presentation/bloc/reset_password/reset_password_cubit.dart'
    as _i56;
import '../../features/dashboard/presentation/bloc/auction_schedule/auction_schedule_cubit.dart'
    as _i831;
import '../../features/dashboard/presentation/bloc/dashboard/dashboard_cubit.dart'
    as _i112;
import '../../features/inbox/data/datasources/inbox_remote_datasource.dart'
    as _i94;
import '../../features/inbox/data/repositories/inbox_repository_impl.dart'
    as _i987;
import '../../features/inbox/di/inbox_module.dart' as _i876;
import '../../features/inbox/domain/repositories/inbox_repository.dart'
    as _i717;
import '../../features/inbox/domain/usecases/inbox_usecases.dart' as _i355;
import '../../features/inbox/presentation/bloc/inbox_cubit.dart' as _i189;
import '../../features/inbox/presentation/bloc/inbox_detail_cubit.dart'
    as _i662;
import '../../features/inbox/presentation/bloc/inbox_unread_cubit.dart'
    as _i827;
import '../../features/inbox/presentation/push/push_device_registrar.dart'
    as _i434;
import '../../features/kyc/data/datasources/kyc_remote_datasource.dart'
    as _i619;
import '../../features/kyc/data/repositories/kyc_repository_impl.dart' as _i832;
import '../../features/kyc/di/kyc_module.dart' as _i671;
import '../../features/kyc/domain/repositories/kyc_repository.dart' as _i1017;
import '../../features/kyc/domain/usecases/get_banks_usecase.dart' as _i369;
import '../../features/kyc/domain/usecases/get_regions_usecase.dart' as _i623;
import '../../features/kyc/domain/usecases/inquire_bank_account_usecase.dart'
    as _i838;
import '../../features/kyc/domain/usecases/scan_ktp_usecase.dart' as _i503;
import '../../features/kyc/domain/usecases/submit_kyc_usecase.dart' as _i25;
import '../../features/kyc/presentation/bloc/address_region/address_region_cubit.dart'
    as _i775;
import '../../features/kyc/presentation/bloc/bank_inquiry/bank_inquiry_cubit.dart'
    as _i117;
import '../../features/kyc/presentation/bloc/bank_list/bank_list_cubit.dart'
    as _i821;
import '../../features/kyc/presentation/bloc/ktp_ocr/ktp_ocr_cubit.dart'
    as _i244;
import '../../features/kyc/presentation/bloc/kyc_submit/kyc_submit_cubit.dart'
    as _i919;
import '../../features/kyc/presentation/state/kyc_draft_store.dart' as _i962;
import '../../features/live_auction/data/datasources/live_auction_socket_datasource.dart'
    as _i302;
import '../../features/live_auction/data/repositories/live_auction_repository_impl.dart'
    as _i439;
import '../../features/live_auction/domain/repositories/live_auction_repository.dart'
    as _i57;
import '../../features/live_auction/domain/usecases/live_auction_usecases.dart'
    as _i891;
import '../../features/live_auction/presentation/bloc/live_auction_bloc.dart'
    as _i470;
import '../../features/npl/data/datasources/npl_remote_datasource.dart'
    as _i631;
import '../../features/npl/data/repositories/npl_repository_impl.dart'
    as _i1022;
import '../../features/npl/di/npl_module.dart' as _i371;
import '../../features/npl/domain/repositories/npl_repository.dart' as _i186;
import '../../features/npl/domain/usecases/get_npl_product_usecase.dart'
    as _i993;
import '../../features/npl/domain/usecases/npl_order_usecases.dart' as _i190;
import '../../features/npl/presentation/bloc/buy_npl/buy_npl_cubit.dart'
    as _i814;
import '../../features/npl/presentation/bloc/buy_npl_confirmation/buy_npl_confirmation_cubit.dart'
    as _i607;
import '../../features/npl/presentation/bloc/npl_list/npl_list_cubit.dart'
    as _i211;
import '../../features/npl/presentation/bloc/npl_order/npl_order_cubit.dart'
    as _i600;
import '../../features/npl/presentation/bloc/npl_product/npl_product_cubit.dart'
    as _i683;
import '../../features/payment/data/datasources/payment_remote_datasource.dart'
    as _i247;
import '../../features/payment/data/repositories/payment_repository_impl.dart'
    as _i265;
import '../../features/payment/di/payment_module.dart' as _i912;
import '../../features/payment/domain/repositories/payment_repository.dart'
    as _i639;
import '../../features/payment/domain/usecases/get_payment_usecase.dart'
    as _i166;
import '../../features/payment/presentation/bloc/payment_guide/payment_guide_cubit.dart'
    as _i159;
import '../../features/payment/presentation/bloc/payment_instructions/payment_instructions_cubit.dart'
    as _i9301;
import '../../features/profile/data/datasources/profile_local_datasource.dart'
    as _i1046;
import '../../features/profile/data/datasources/profile_remote_datasource.dart'
    as _i327;
import '../../features/profile/data/repositories/profile_repository_impl.dart'
    as _i334;
import '../../features/profile/di/profile_module.dart' as _i1052;
import '../../features/profile/domain/repositories/profile_repository.dart'
    as _i894;
import '../../features/profile/domain/usecases/get_profile_usecase.dart'
    as _i965;
import '../../features/profile/presentation/bloc/logout/logout_cubit.dart'
    as _i837;
import '../../features/profile/presentation/bloc/profile/profile_cubit.dart'
    as _i206;
import '../../features/promo/data/datasources/promo_remote_datasource.dart'
    as _i560;
import '../../features/promo/data/repositories/promo_repository_impl.dart'
    as _i1008;
import '../../features/promo/di/promo_module.dart' as _i840;
import '../../features/promo/domain/repositories/promo_repository.dart'
    as _i536;
import '../../features/promo/domain/usecases/promo_usecases.dart' as _i999;
import '../../features/promo/presentation/bloc/promo_detail/promo_detail_cubit.dart'
    as _i35;
import '../../features/promo/presentation/bloc/promo_list/promo_list_cubit.dart'
    as _i841;
import '../bloc/notification_bloc.dart' as _i1015;
import '../firebase/firebase_services.dart' as _i454;
import '../firebase/notification_service.dart' as _i650;
import '../firebase/remote_config_service.dart' as _i130;
import '../network/dio_client.dart' as _i667;
import '../network/interceptors/api_envelope_interceptor.dart' as _i1053;
import '../network/interceptors/auth_interceptor.dart' as _i745;
import '../network/interceptors/logging_interceptor.dart' as _i344;
import '../network/interceptors/mock_interceptor.dart' as _i392;
import '../network/interceptors/retry_interceptor.dart' as _i914;
import '../network/mock/mock_api.dart' as _i1005;
import '../services/camera_service.dart' as _i860;
import '../services/connectivity_service.dart' as _i47;
import '../services/device_id_service.dart' as _i148;
import '../services/file_picker_service.dart' as _i108;
import '../services/permission_service.dart' as _i165;
import '../services/socket/app_socket_service.dart' as _i145;
import '../services/socket/mock_socket.dart' as _i701;
import '../services/socket/socket_module.dart' as _i982;
import '../services/token_service.dart' as _i227;
import 'app_module.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final mockModule = _$MockModule();
    final appModule = _$AppModule();
    final socketModule = _$SocketModule();
    final articleModule = _$ArticleModule();
    final auctionModule = _$AuctionModule();
    final authModule = _$AuthModule();
    final inboxModule = _$InboxModule();
    final kycModule = _$KycModule();
    final nplModule = _$NplModule();
    final paymentModule = _$PaymentModule();
    final profileModule = _$ProfileModule();
    final promoModule = _$PromoModule();
    gh.factory<_i814.BuyNplCubit>(() => _i814.BuyNplCubit());
    gh.singleton<_i1005.MockRegistry>(() => mockModule.mockRegistry);
    gh.singleton<_i701.MockSocketRegistry>(() => mockModule.mockSocketRegistry);
    gh.singleton<_i1053.ApiEnvelopeInterceptor>(
      () => _i1053.ApiEnvelopeInterceptor(),
    );
    gh.singleton<_i344.LoggingInterceptor>(() => _i344.LoggingInterceptor());
    gh.singleton<_i914.RetryInterceptor>(() => _i914.RetryInterceptor());
    gh.lazySingleton<_i183.ImagePicker>(() => appModule.imagePicker);
    gh.lazySingleton<_i895.Connectivity>(() => appModule.connectivity);
    gh.lazySingleton<_i962.KycDraftStore>(() => _i962.KycDraftStore());
    gh.lazySingleton<_i454.CrashlyticsService>(
      () => _i454.FirebaseCrashlyticsService(),
    );
    gh.lazySingleton<_i108.FilePickerService>(
      () => _i108.FilePickerServiceImpl(),
    );
    gh.lazySingleton<_i165.PermissionService>(
      () => _i165.PermissionServiceImpl(),
    );
    gh.lazySingleton<_i148.DeviceIdService>(() => _i148.HiveDeviceIdService());
    gh.lazySingleton<_i992.AuthLocalDataSource>(
      () => _i992.HiveAuthLocalDataSource(),
    );
    gh.factory<_i595.AuctionDataSource>(() => _i595.AuctionDummyDataSource());
    gh.lazySingleton<_i454.AnalyticsService>(
      () => _i454.FirebaseAnalyticsService(),
    );
    gh.lazySingleton<_i130.RemoteConfigService>(
      () => _i130.FirebaseRemoteConfigService(),
    );
    gh.lazySingleton<_i227.TokenService>(() => _i227.HiveTokenService());
    gh.lazySingleton<_i650.NotificationService>(
      () => _i650.AppNotificationService(),
    );
    gh.singleton<_i392.MockInterceptor>(
      () => _i392.MockInterceptor(gh<_i1005.MockRegistry>()),
    );
    gh.lazySingleton<_i1046.ProfileLocalDataSource>(
      () => _i1046.HiveProfileLocalDataSource(),
    );
    gh.singleton<_i745.AuthInterceptor>(
      () => _i745.AuthInterceptor(gh<_i227.TokenService>()),
    );
    gh.factory<_i1015.NotificationBloc>(
      () => _i1015.NotificationBloc(gh<_i650.NotificationService>()),
    );
    gh.lazySingleton<_i145.AppSocketService>(
      () => socketModule.socketService(
        gh<_i701.MockSocketRegistry>(),
        gh<_i227.TokenService>(),
      ),
    );
    gh.singleton<_i667.DioClient>(
      () => _i667.DioClient(
        gh<_i745.AuthInterceptor>(),
        gh<_i344.LoggingInterceptor>(),
        gh<_i914.RetryInterceptor>(),
        gh<_i392.MockInterceptor>(),
        gh<_i1053.ApiEnvelopeInterceptor>(),
      ),
    );
    gh.lazySingleton<_i860.CameraService>(
      () => _i860.CameraServiceImpl(gh<_i183.ImagePicker>()),
    );
    gh.lazySingleton<_i787.ArticleRemoteDataSource>(
      () => articleModule.articleRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i605.AuctionRemoteDataSource>(
      () => auctionModule.auctionRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i161.AuthRemoteDataSource>(
      () => authModule.authRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i94.InboxRemoteDataSource>(
      () => inboxModule.inboxRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i619.KycRemoteDataSource>(
      () => kycModule.kycRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i631.NplRemoteDataSource>(
      () => nplModule.nplRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i247.PaymentRemoteDataSource>(
      () => paymentModule.paymentRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i327.ProfileRemoteDataSource>(
      () => profileModule.profileRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i560.PromoRemoteDataSource>(
      () => promoModule.promoRemoteDataSource(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i717.InboxRepository>(
      () => _i987.InboxRepositoryImpl(gh<_i94.InboxRemoteDataSource>()),
    );
    gh.lazySingleton<_i894.ProfileRepository>(
      () => _i334.ProfileRepositoryImpl(
        gh<_i327.ProfileRemoteDataSource>(),
        gh<_i1046.ProfileLocalDataSource>(),
      ),
    );
    gh.factory<_i965.GetProfileUseCase>(
      () => _i965.GetProfileUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i965.GetCachedProfileUseCase>(
      () => _i965.GetCachedProfileUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.factory<_i965.CacheKycStatusUseCase>(
      () => _i965.CacheKycStatusUseCase(gh<_i894.ProfileRepository>()),
    );
    gh.lazySingleton<_i47.ConnectivityService>(
      () => _i47.ConnectivityServiceImpl(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i1017.KycRepository>(
      () => _i832.KycRepositoryImpl(gh<_i619.KycRemoteDataSource>()),
    );
    gh.factory<_i355.GetNotificationsUseCase>(
      () => _i355.GetNotificationsUseCase(gh<_i717.InboxRepository>()),
    );
    gh.factory<_i355.GetNotificationDetailUseCase>(
      () => _i355.GetNotificationDetailUseCase(gh<_i717.InboxRepository>()),
    );
    gh.factory<_i355.GetUnreadNotificationCountUseCase>(
      () =>
          _i355.GetUnreadNotificationCountUseCase(gh<_i717.InboxRepository>()),
    );
    gh.factory<_i355.MarkNotificationReadUseCase>(
      () => _i355.MarkNotificationReadUseCase(gh<_i717.InboxRepository>()),
    );
    gh.factory<_i355.MarkAllNotificationsReadUseCase>(
      () => _i355.MarkAllNotificationsReadUseCase(gh<_i717.InboxRepository>()),
    );
    gh.factory<_i355.RegisterPushDeviceUseCase>(
      () => _i355.RegisterPushDeviceUseCase(gh<_i717.InboxRepository>()),
    );
    gh.lazySingleton<_i536.PromoRepository>(
      () => _i1008.PromoRepositoryImpl(gh<_i560.PromoRemoteDataSource>()),
    );
    gh.lazySingleton<_i639.PaymentRepository>(
      () => _i265.PaymentRepositoryImpl(gh<_i247.PaymentRemoteDataSource>()),
    );
    gh.lazySingleton<_i788.AuthRepository>(
      () => _i153.AuthRepositoryImpl(
        gh<_i161.AuthRemoteDataSource>(),
        gh<_i992.AuthLocalDataSource>(),
        gh<_i227.TokenService>(),
        gh<_i148.DeviceIdService>(),
      ),
    );
    gh.lazySingleton<_i186.NplRepository>(
      () => _i1022.NplRepositoryImpl(gh<_i631.NplRemoteDataSource>()),
    );
    gh.factory<_i662.InboxDetailCubit>(
      () => _i662.InboxDetailCubit(
        gh<_i355.GetNotificationDetailUseCase>(),
        gh<_i355.MarkNotificationReadUseCase>(),
      ),
    );
    gh.factory<_i206.ProfileCubit>(
      () => _i206.ProfileCubit(gh<_i965.GetProfileUseCase>()),
    );
    gh.factory<_i302.LiveAuctionSocketDataSource>(
      () => _i302.LiveAuctionSocketDataSourceImpl(gh<_i145.AppSocketService>()),
    );
    gh.factory<_i827.InboxUnreadCubit>(
      () =>
          _i827.InboxUnreadCubit(gh<_i355.GetUnreadNotificationCountUseCase>()),
    );
    gh.factory<_i369.GetBanksUseCase>(
      () => _i369.GetBanksUseCase(gh<_i1017.KycRepository>()),
    );
    gh.factory<_i623.GetRegionsUseCase>(
      () => _i623.GetRegionsUseCase(gh<_i1017.KycRepository>()),
    );
    gh.factory<_i838.InquireBankAccountUseCase>(
      () => _i838.InquireBankAccountUseCase(gh<_i1017.KycRepository>()),
    );
    gh.factory<_i503.ScanKtpUseCase>(
      () => _i503.ScanKtpUseCase(gh<_i1017.KycRepository>()),
    );
    gh.factory<_i25.SubmitKycUseCase>(
      () => _i25.SubmitKycUseCase(gh<_i1017.KycRepository>()),
    );
    gh.factory<_i919.KycSubmitCubit>(
      () => _i919.KycSubmitCubit(
        gh<_i25.SubmitKycUseCase>(),
        gh<_i965.CacheKycStatusUseCase>(),
      ),
    );
    gh.lazySingleton<_i256.AuctionRepository>(
      () => _i350.AuctionRepositoryImpl(
        gh<_i595.AuctionDataSource>(),
        gh<_i605.AuctionRemoteDataSource>(),
      ),
    );
    gh.factory<_i999.GetPromosUseCase>(
      () => _i999.GetPromosUseCase(gh<_i536.PromoRepository>()),
    );
    gh.factory<_i999.GetPromoDetailUseCase>(
      () => _i999.GetPromoDetailUseCase(gh<_i536.PromoRepository>()),
    );
    gh.factory<_i189.InboxCubit>(
      () => _i189.InboxCubit(
        gh<_i355.GetNotificationsUseCase>(),
        gh<_i355.MarkNotificationReadUseCase>(),
        gh<_i355.MarkAllNotificationsReadUseCase>(),
      ),
    );
    gh.factory<_i775.AddressRegionCubit>(
      () => _i775.AddressRegionCubit(gh<_i623.GetRegionsUseCase>()),
    );
    gh.factory<_i1051.GetAuctionDetailUseCase>(
      () => _i1051.GetAuctionDetailUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i297.GetAuctionListUseCase>(
      () => _i297.GetAuctionListUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i694.GetAuctionScheduleUseCase>(
      () => _i694.GetAuctionScheduleUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i687.GetAuctionsByCategoryUseCase>(
      () => _i687.GetAuctionsByCategoryUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i420.VerifyNplUseCase>(
      () => _i420.VerifyNplUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i420.GetVerifiedNplUseCase>(
      () => _i420.GetVerifiedNplUseCase(gh<_i256.AuctionRepository>()),
    );
    gh.factory<_i166.GetPaymentUseCase>(
      () => _i166.GetPaymentUseCase(gh<_i639.PaymentRepository>()),
    );
    gh.lazySingleton<_i904.ArticleRepository>(
      () => _i473.ArticleRepositoryImpl(gh<_i787.ArticleRemoteDataSource>()),
    );
    gh.factory<_i906.AuctionDetailCubit>(
      () => _i906.AuctionDetailCubit(gh<_i1051.GetAuctionDetailUseCase>()),
    );
    gh.factory<_i821.BankListCubit>(
      () => _i821.BankListCubit(gh<_i369.GetBanksUseCase>()),
    );
    gh.factory<_i911.ForgotPasswordUseCase>(
      () => _i911.ForgotPasswordUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i911.VerifyResetOtpUseCase>(
      () => _i911.VerifyResetOtpUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i911.ResetPasswordUseCase>(
      () => _i911.ResetPasswordUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i26.GetCachedAuthUseCase>(
      () => _i26.GetCachedAuthUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i985.LoginUseCase>(
      () => _i985.LoginUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i726.LogoutUseCase>(
      () => _i726.LogoutUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i880.RequestOtpUseCase>(
      () => _i880.RequestOtpUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i880.VerifyOtpUseCase>(
      () => _i880.VerifyOtpUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i880.ResendOtpUseCase>(
      () => _i880.ResendOtpUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i48.RegisterUseCase>(
      () => _i48.RegisterUseCase(gh<_i788.AuthRepository>()),
    );
    gh.factory<_i200.GetArticlesUseCase>(
      () => _i200.GetArticlesUseCase(gh<_i904.ArticleRepository>()),
    );
    gh.factory<_i200.GetArticleDetailUseCase>(
      () => _i200.GetArticleDetailUseCase(gh<_i904.ArticleRepository>()),
    );
    gh.factory<_i112.DashboardCubit>(
      () => _i112.DashboardCubit(
        gh<_i26.GetCachedAuthUseCase>(),
        gh<_i965.GetCachedProfileUseCase>(),
        gh<_i965.GetProfileUseCase>(),
      ),
    );
    gh.factory<_i35.PromoDetailCubit>(
      () => _i35.PromoDetailCubit(gh<_i999.GetPromoDetailUseCase>()),
    );
    gh.factory<_i269.NplVerifyCubit>(
      () => _i269.NplVerifyCubit(
        gh<_i420.VerifyNplUseCase>(),
        gh<_i420.GetVerifiedNplUseCase>(),
      ),
    );
    gh.factory<_i993.GetNplProductUseCase>(
      () => _i993.GetNplProductUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i190.GetPaymentMethodsUseCase>(
      () => _i190.GetPaymentMethodsUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i190.CreateNplOrderUseCase>(
      () => _i190.CreateNplOrderUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i190.GetNplOrderUseCase>(
      () => _i190.GetNplOrderUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i190.GetNplBillsUseCase>(
      () => _i190.GetNplBillsUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i190.GetActiveNplsUseCase>(
      () => _i190.GetActiveNplsUseCase(gh<_i186.NplRepository>()),
    );
    gh.factory<_i208.LoginBloc>(
      () => _i208.LoginBloc(
        gh<_i985.LoginUseCase>(),
        gh<_i454.AnalyticsService>(),
        gh<_i454.CrashlyticsService>(),
      ),
    );
    gh.factory<_i642.ArticleListCubit>(
      () => _i642.ArticleListCubit(gh<_i200.GetArticlesUseCase>()),
    );
    gh.factory<_i52.AuthCubit>(
      () => _i52.AuthCubit(
        gh<_i370.LogoutUseCase>(),
        gh<_i370.GetCachedAuthUseCase>(),
        gh<_i454.AnalyticsService>(),
      ),
    );
    gh.factory<_i244.KtpOcrCubit>(
      () => _i244.KtpOcrCubit(gh<_i503.ScanKtpUseCase>()),
    );
    gh.factory<_i607.BuyNplConfirmationCubit>(
      () => _i607.BuyNplConfirmationCubit(
        gh<_i190.GetPaymentMethodsUseCase>(),
        gh<_i190.CreateNplOrderUseCase>(),
      ),
    );
    gh.factory<_i166.GetPaymentInstructionsUseCase>(
      () => _i166.GetPaymentInstructionsUseCase(gh<_i639.PaymentRepository>()),
    );
    gh.factory<_i9301.PaymentInstructionsCubit>(
      () => _i9301.PaymentInstructionsCubit(gh<_i166.GetPaymentInstructionsUseCase>()),
    );
    gh.factory<_i166.SimulatePaymentUseCase>(
      () => _i166.SimulatePaymentUseCase(gh<_i639.PaymentRepository>()),
    );
    gh.factory<_i159.PaymentGuideCubit>(
      () => _i159.PaymentGuideCubit(
        gh<_i166.GetPaymentUseCase>(),
        gh<_i166.SimulatePaymentUseCase>(),
      ),
    );
    gh.factory<_i56.ResetPasswordCubit>(
      () => _i56.ResetPasswordCubit(gh<_i911.ResetPasswordUseCase>()),
    );
    gh.factory<_i117.BankInquiryCubit>(
      () => _i117.BankInquiryCubit(gh<_i838.InquireBankAccountUseCase>()),
    );
    gh.factory<_i423.CategoryBloc>(
      () => _i423.CategoryBloc(gh<_i687.GetAuctionsByCategoryUseCase>()),
    );
    gh.singleton<_i180.AppRouter>(
      () => _i180.AppRouter(gh<_i26.GetCachedAuthUseCase>()),
    );
    gh.factory<_i841.PromoListCubit>(
      () => _i841.PromoListCubit(gh<_i999.GetPromosUseCase>()),
    );
    gh.factory<_i831.AuctionScheduleCubit>(
      () => _i831.AuctionScheduleCubit(gh<_i694.GetAuctionScheduleUseCase>()),
    );
    gh.lazySingleton<_i434.PushDeviceRegistrar>(
      () => _i434.PushDeviceRegistrar(
        gh<_i650.NotificationService>(),
        gh<_i148.DeviceIdService>(),
        gh<_i355.RegisterPushDeviceUseCase>(),
        gh<_i26.GetCachedAuthUseCase>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i191.AuctionListBloc>(
      () => _i191.AuctionListBloc(gh<_i297.GetAuctionListUseCase>()),
    );
    gh.factory<_i57.LiveAuctionRepository>(
      () => _i439.LiveAuctionRepositoryImpl(
        gh<_i302.LiveAuctionSocketDataSource>(),
      ),
    );
    gh.factory<_i830.ArticleDetailCubit>(
      () => _i830.ArticleDetailCubit(gh<_i200.GetArticleDetailUseCase>()),
    );
    gh.factory<_i210.RegisterBloc>(
      () => _i210.RegisterBloc(gh<_i48.RegisterUseCase>()),
    );
    gh.factory<_i951.ForgotPasswordCubit>(
      () => _i951.ForgotPasswordCubit(gh<_i911.ForgotPasswordUseCase>()),
    );
    gh.factory<_i332.JoinAuctionCubit>(
      () => _i332.JoinAuctionCubit(gh<_i297.GetAuctionListUseCase>()),
    );
    gh.factory<_i75.OtpBloc>(
      () => _i75.OtpBloc(
        gh<_i880.RequestOtpUseCase>(),
        gh<_i880.VerifyOtpUseCase>(),
        gh<_i880.ResendOtpUseCase>(),
        gh<_i911.VerifyResetOtpUseCase>(),
        gh<_i454.AnalyticsService>(),
        gh<_i454.CrashlyticsService>(),
      ),
    );
    gh.factory<_i211.NplBillsCubit>(
      () => _i211.NplBillsCubit(gh<_i190.GetNplBillsUseCase>()),
    );
    gh.factory<_i837.LogoutCubit>(
      () => _i837.LogoutCubit(
        gh<_i726.LogoutUseCase>(),
        gh<_i454.AnalyticsService>(),
        gh<_i454.CrashlyticsService>(),
      ),
    );
    gh.factory<_i683.NplProductCubit>(
      () => _i683.NplProductCubit(gh<_i993.GetNplProductUseCase>()),
    );
    gh.factory<_i211.ActiveNplsCubit>(
      () => _i211.ActiveNplsCubit(gh<_i190.GetActiveNplsUseCase>()),
    );
    gh.factory<_i600.NplOrderCubit>(
      () => _i600.NplOrderCubit(gh<_i190.GetNplOrderUseCase>()),
    );
    gh.factory<_i891.WatchLiveAuctionEventsUseCase>(
      () =>
          _i891.WatchLiveAuctionEventsUseCase(gh<_i57.LiveAuctionRepository>()),
    );
    gh.factory<_i891.WatchLiveAuctionConnectionUseCase>(
      () => _i891.WatchLiveAuctionConnectionUseCase(
        gh<_i57.LiveAuctionRepository>(),
      ),
    );
    gh.factory<_i891.JoinLiveAuctionUseCase>(
      () => _i891.JoinLiveAuctionUseCase(gh<_i57.LiveAuctionRepository>()),
    );
    gh.factory<_i891.PlaceLiveBidUseCase>(
      () => _i891.PlaceLiveBidUseCase(gh<_i57.LiveAuctionRepository>()),
    );
    gh.factory<_i891.ResyncLiveAuctionUseCase>(
      () => _i891.ResyncLiveAuctionUseCase(gh<_i57.LiveAuctionRepository>()),
    );
    gh.factory<_i891.LeaveLiveAuctionUseCase>(
      () => _i891.LeaveLiveAuctionUseCase(gh<_i57.LiveAuctionRepository>()),
    );
    gh.factory<_i470.LiveAuctionBloc>(
      () => _i470.LiveAuctionBloc(
        gh<_i891.WatchLiveAuctionEventsUseCase>(),
        gh<_i891.WatchLiveAuctionConnectionUseCase>(),
        gh<_i891.JoinLiveAuctionUseCase>(),
        gh<_i891.PlaceLiveBidUseCase>(),
        gh<_i891.ResyncLiveAuctionUseCase>(),
        gh<_i891.LeaveLiveAuctionUseCase>(),
        gh<_i1051.GetAuctionDetailUseCase>(),
      ),
    );
    return this;
  }
}

class _$MockModule extends _i53.MockModule {}

class _$AppModule extends _i460.AppModule {}

class _$SocketModule extends _i982.SocketModule {}

class _$ArticleModule extends _i1030.ArticleModule {}

class _$AuctionModule extends _i271.AuctionModule {}

class _$AuthModule extends _i433.AuthModule {}

class _$InboxModule extends _i876.InboxModule {}

class _$KycModule extends _i671.KycModule {}

class _$NplModule extends _i371.NplModule {}

class _$PaymentModule extends _i912.PaymentModule {}

class _$ProfileModule extends _i1052.ProfileModule {}

class _$PromoModule extends _i840.PromoModule {}
