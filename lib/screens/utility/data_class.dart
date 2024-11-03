class DataPlan {
  final String name;
  final String variationCode;
  final String variationAmount;

  DataPlan(
      {required this.name,
      required this.variationCode,
      required this.variationAmount});

  factory DataPlan.fromJson(Map<String, dynamic> json) {
    return DataPlan(
      name: json['name'],
      variationCode: json['variation_code'],
      variationAmount: json['variation_amount'],
    );
  }
}
