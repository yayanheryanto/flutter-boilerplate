part of 'npl_product_cubit.dart';

enum NplProductStatus { loading, loaded, failure }

class NplProductState extends Equatable {
  final NplProductStatus status;
  final NplProduct? product;
  final String? errorMessage;

  const NplProductState({this.status = NplProductStatus.loading, this.product, this.errorMessage});

  @override
  List<Object?> get props => [status, product, errorMessage];
}
