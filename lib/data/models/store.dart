class Store {
  final int id;
  final String name;
  final String category;
  final double rating;
  final String address;
  final String hours;
  final String phone;
  final String manager;
  final String imageUrl;
  final String logo;
  // Offset from user location in degrees
  final double latOffset;
  final double lngOffset;

  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.address,
    required this.hours,
    required this.phone,
    required this.manager,
    required this.imageUrl,
    required this.logo,
    required this.latOffset,
    required this.lngOffset,
  });
}
