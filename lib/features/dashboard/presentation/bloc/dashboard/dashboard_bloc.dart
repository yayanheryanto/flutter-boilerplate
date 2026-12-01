import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/features/auth/domain/usecases/auth/get_cached_usecase.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

@injectable
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetCachedAuthUseCase _getCachedAuth;

  DashboardBloc(this._getCachedAuth) : super(const DashboardState()) {
    on<DashboardTabChanged>((event, emit) => emit(state.copyWith(navigationIndex: event.index)));
    on<DashboardAccountStatusRequested>((event, emit) async {
      final result = await _getCachedAuth();
      // Sesi tidak terbaca → anggap belum verifikasi agar kartu tetap tampil.
      final verified = result.fold((_) => false, (auth) => auth?.isAccountVerified ?? false);
      emit(state.copyWith(isAccountVerified: verified));
    });
    on<DashboardRefreshRequested>((event, emit) async {
      add(const DashboardAccountStatusRequested());
      emit(state.copyWith(isRefreshing: true));
      await Future<void>.delayed(const Duration(milliseconds: 800));
      emit(state.copyWith(isRefreshing: false));
    });
  }
}
