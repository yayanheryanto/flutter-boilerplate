import 'dart:async';

import 'package:emas/features/auth/domain/entities/auth_entity.dart';
import 'package:emas/features/auth/domain/usecases/auth/auth_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:emas/core/firebase/firebase_services.dart';

part 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final LogoutUseCase _logoutUseCase;
  final GetCachedAuthUseCase _getCachedAuthUseCase;
  final AnalyticsService _analyticsService;

  AuthCubit(
    this._logoutUseCase,
    this._getCachedAuthUseCase,
    this._analyticsService,
  ) : super(const AuthInitial());

  Future<void> logout() async {
    emit(const AuthLoading());

    final result = await _logoutUseCase();
    if (isClosed) return;

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) {
        unawaited(_analyticsService.setUserId(null));
        emit(const AuthUnauthenticated());
      },
    );
  }

  /// Sesi tersimpan masih berlaku → [AuthAuthenticated].
  Future<void> checkCache() async {
    emit(const AuthLoading());

    final result = await _getCachedAuthUseCase();
    if (isClosed) return;

    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (auth) {
        if (auth != null && !auth.isTokenExpired) {
          emit(AuthAuthenticated(auth: auth));
        } else {
          emit(const AuthUnauthenticated());
        }
      },
    );
  }
}
