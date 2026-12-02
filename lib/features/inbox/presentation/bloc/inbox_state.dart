part of 'inbox_cubit.dart';

sealed class InboxState extends Equatable {
  const InboxState();

  @override
  List<Object?> get props => [];
}

final class InboxLoading extends InboxState {
  const InboxLoading();
}

final class InboxLoaded extends InboxState {
  final List<InboxNotification> items;

  const InboxLoaded(this.items);

  int get unreadCount => items.where((n) => !n.isRead).length;

  @override
  List<Object?> get props => [items];
}

final class InboxFailure extends InboxState {
  final String message;

  const InboxFailure(this.message);

  @override
  List<Object?> get props => [message];
}
