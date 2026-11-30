import '../../../home/data/models/product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;
  final int quantity;
  final bool isSelected;

  const CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.isSelected = true,
  });

  double get lineTotal => product.price * quantity;

  String get formattedLineTotal => ProductModel.formatCurrency(lineTotal);

  CartItemModel copyWith({
    String? id,
    ProductModel? product,
    int? quantity,
    bool? isSelected,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
