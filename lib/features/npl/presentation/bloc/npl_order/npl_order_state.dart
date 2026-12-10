part of 'npl_order_cubit.dart';

enum NplOrderStatus { loading, loaded, failure }

class NplOrderState extends Equatable {
  final NplOrderStatus status;
  final NplOrder? order;
  final String? errorMessage;

  const NplOrderState({this.status = NplOrderStatus.loading, this.order, this.errorMessage});

  @override
  List<Object?> get props => [status, order, errorMessage];
}
