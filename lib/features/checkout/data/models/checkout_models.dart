import '../../../../core/constants/bd_locations.dart';
import '../../../home/data/models/product_model.dart';
import '../../../orders/data/models/order_model.dart';

class CheckoutItem {
  final ProductModel product;
  final int quantity;

  const CheckoutItem({
    required this.product,
    required this.quantity,
  });

  double get lineTotal => product.price * quantity;

  String get formattedLineTotal => ProductModel.formatCurrency(lineTotal);
}

class CheckoutArgs {
  final List<CheckoutItem> items;
  final bool isFromCart;
  final String? voucherCode;
  final double discountAmount;

  const CheckoutArgs({
    required this.items,
    this.isFromCart = false,
    this.voucherCode,
    this.discountAmount = 0.0,
  });
}

class CustomerAddressModel {
  final String fullName;
  final String phone;
  final String division;
  final String district;
  final String upazila;
  final String exactLocation;
  final String deliveryNote;
  final bool saveToProfile;
  final String? _rawAddressOverride;

  const CustomerAddressModel({
    required this.fullName,
    required this.phone,
    String? address,
    this.division = BdLocations.defaultDivision,
    this.district = BdLocations.defaultDistrict,
    this.upazila = BdLocations.defaultUpazila,
    this.exactLocation = '',
    this.deliveryNote = '',
    this.saveToProfile = false,
  }) : _rawAddressOverride = address;

  factory CustomerAddressModel.fromRaw({
    required String fullName,
    required String phone,
    required String rawAddress,
    String deliveryNote = '',
    bool saveToProfile = false,
  }) {
    final parsed = BdLocations.parseAddress(rawAddress);
    return CustomerAddressModel(
      fullName: fullName,
      phone: phone,
      division: parsed.division,
      district: parsed.district,
      upazila: parsed.upazila,
      exactLocation: parsed.exactLocation,
      deliveryNote: deliveryNote,
      saveToProfile: saveToProfile,
    );
  }

  String get address {
    if (_rawAddressOverride != null &&
        _rawAddressOverride.trim().isNotEmpty &&
        exactLocation.trim().isEmpty) {
      return _rawAddressOverride.trim();
    }
    return BdLocations.formatAddress(
      division: division,
      district: district,
      upazila: upazila,
      exactLocation: exactLocation,
    );
  }

  String get areaSummary => '$upazila, $district, $division';

  bool sameDetailsAs(CustomerAddressModel other) {
    return fullName.trim() == other.fullName.trim() &&
        phone.trim() == other.phone.trim() &&
        division == other.division &&
        district == other.district &&
        upazila == other.upazila &&
        exactLocation.trim() == other.exactLocation.trim() &&
        deliveryNote.trim() == other.deliveryNote.trim();
  }

  CustomerAddressModel copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? division,
    String? district,
    String? upazila,
    String? exactLocation,
    String? deliveryNote,
    bool? saveToProfile,
  }) {
    return CustomerAddressModel(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address,
      division: division ?? this.division,
      district: district ?? this.district,
      upazila: upazila ?? this.upazila,
      exactLocation: exactLocation ?? this.exactLocation,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      saveToProfile: saveToProfile ?? this.saveToProfile,
    );
  }
}

class OrderConfirmationModel {
  final String orderNumber;
  final double totalAmount;
  final String paymentMethod;
  final int itemCount;
  final OrderModel? order;

  const OrderConfirmationModel({
    required this.orderNumber,
    required this.totalAmount,
    required this.paymentMethod,
    required this.itemCount,
    this.order,
  });

  String get formattedTotal => ProductModel.formatCurrency(totalAmount);
}
