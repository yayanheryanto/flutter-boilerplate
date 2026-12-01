part of 'kyc_submit_cubit.dart';

sealed class KycSubmitState extends Equatable {
  const KycSubmitState();

  @override
  List<Object?> get props => [];
}

final class KycSubmitIdle extends KycSubmitState {
  const KycSubmitIdle();
}

final class KycSubmitInProgress extends KycSubmitState {
  const KycSubmitInProgress();
}

final class KycSubmitSuccess extends KycSubmitState {
  final KycSubmissionResult result;

  const KycSubmitSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

final class KycSubmitFailure extends KycSubmitState {
  final String message;

  const KycSubmitFailure(this.message);

  @override
  List<Object?> get props => [message];
}
