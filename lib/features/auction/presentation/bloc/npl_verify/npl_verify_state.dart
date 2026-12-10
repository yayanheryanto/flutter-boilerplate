part of 'npl_verify_cubit.dart';

enum NplVerifyStatus { idle, loading, success, failure }

class NplVerifyState extends Equatable {
  final NplVerifyStatus status;
  final String? errorMessage;

  const NplVerifyState({this.status = NplVerifyStatus.idle, this.errorMessage});

  @override
  List<Object?> get props => [status, errorMessage];
}
