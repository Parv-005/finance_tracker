class TransactionModel {
  String description;
  double amount;
  String category;
  bool isIncome;
  String date;

  TransactionModel({
    required this.description,
    required this.amount,
    required this.category,
    required this.isIncome,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      "description": description,
      "amount": amount,
      "category": category,
      "isIncome": isIncome,
      "date": date,
    };
  }

factory TransactionModel.fromJson(Map<String, dynamic> json) {
  return TransactionModel(
    description: json["description"] ?? "",
    amount: (json["amount"] ?? 0).toDouble(),
    category: json["category"] ?? "Other",
    isIncome: json["isIncome"] ?? false,
    date: json["date"] ?? DateTime.now().toString(),
  );
}

}
