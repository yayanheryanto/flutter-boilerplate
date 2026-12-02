part of 'inbox_detail_cubit.dart';

sealed class InboxDetailState extends Equatable {
  const InboxDetailState();

  @override
  List<Object?> get props => [];
}

final class InboxDetailLoading extends InboxDetailState {
  const InboxDetailLoading();
}

final class InboxDetailLoaded extends InboxDetailState {
  final InboxNotification item;

  const InboxDetailLoaded(this.item);

  @override
  List<Object?> get props => [item];
}

final class InboxDetailFailure extends InboxDetailState {
  final String message;

  const InboxDetailFailure(this.message);

  @override
  List<Object?> get props => [message];
}
