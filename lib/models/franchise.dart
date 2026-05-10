class Franchise {
  final String name;
  final String address;
  final List<String> cuisines;
  final bool isOpen;
  final double rating;
  final int minDeliveryTime;
  final int maxDeliveryTime;
  final double deliveryFee;

  Franchise({
    required this.name,
    required this.address,
    required this.cuisines,
    required this.isOpen,
    required this.rating,
    required this.minDeliveryTime,
    required this.maxDeliveryTime,
    required this.deliveryFee,
  });
}