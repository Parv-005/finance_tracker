class Budget {
  final String id;
  final String category;
  final double monthlyLimit;

  Budget({
    String? id,
    required this.category,
    required this.monthlyLimit,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'monthlyLimit': monthlyLimit,
      };

  factory Budget.fromJson(Map<String, dynamic> json) => Budget(
        id: json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
        category: json['category'] ?? '',
        monthlyLimit: (json['monthlyLimit'] ?? 0).toDouble(),
      );

  Budget copyWith({
    String? id,
    String? category,
    double? monthlyLimit,
  }) =>
      Budget(
        id: id ?? this.id,
        category: category ?? this.category,
        monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Budget && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
