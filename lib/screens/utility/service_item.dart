class ProviderServiceItem {
  final String label;
  final String name;
  final String image;

  ProviderServiceItem(
      {required this.name, required this.label, required this.image});

  factory ProviderServiceItem.fromJson(Map<String, dynamic> json) {
    return ProviderServiceItem(
      name: json['serviceID'],
      label: json['name'],
      image: json['image'],
    );
  }
}
