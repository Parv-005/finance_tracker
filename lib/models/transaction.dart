class TransactionModel {
  final String id;
  String description;
  double amount;
  String category;
  bool isIncome;
  String date;

  TransactionModel({
    String? id,
    required this.description,
    required this.amount,
    required this.category,
    required this.isIncome,
    required this.date,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  TransactionModel copyWith({
    String? id,
    String? description,
    double? amount,
    String? category,
    bool? isIncome,
    String? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      isIncome: isIncome ?? this.isIncome,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "description": description,
      "amount": amount,
      "category": category,
      "isIncome": isIncome,
      "date": date,
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json["id"] ?? DateTime.now().microsecondsSinceEpoch.toString(),
      description: json["description"] ?? "",
      amount: (json["amount"] ?? 0).toDouble(),
      category: json["category"] ?? "Other",
      isIncome: json["isIncome"] ?? false,
      date: json["date"] ?? DateTime.now().toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModel && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'TransactionModel(id: $id, description: $description, amount: $amount, category: $category, isIncome: $isIncome, date: $date)';
}
