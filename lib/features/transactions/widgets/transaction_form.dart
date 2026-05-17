import 'package:flutter/material.dart';
import '../../../models/transaction.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class TransactionForm extends StatefulWidget {
  final List<String> categories;
  const TransactionForm({super.key, required this.categories});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _descController = TextEditingController();
  final _amountController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedCategory;
  final bool _isIncome = false;

  String? _descriptionError;
  String? _amountError;
  String? _categoryError;

  String? _validateDescription(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Description is required';
    if (text.length < 2) return 'Description too short (min 2 chars)';
    if (text.length > 100) return 'Description too long (max 100 chars)';
    return null;
  }

  String? _validateAmount(String? value) {
    final amt = double.tryParse(value ?? '');
    if (amt == null) return 'Enter a valid number';
    if (amt <= 0) return 'Amount must be greater than 0';
    if (amt > 999999999) return 'Amount too large';
    return null;
  }

  void _submit() {
    final desc = _descController.text.trim();
    final amt = double.tryParse(_amountController.text) ?? 0;

    setState(() {
      _descriptionError = _validateDescription(desc);
      _amountError = _validateAmount(_amountController.text);
      _categoryError = _selectedCategory == null ? 'Select a category' : null;
    });

    if (_descriptionError == null &&
        _amountError == null &&
        _categoryError == null) {
      final tx = TransactionModel(
        description: desc,
        amount: amt,
        category: _selectedCategory!,
        isIncome: _isIncome,
        date: _selectedDate.toString(),
      );
      Navigator.pop(context, tx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  "Add Transaction",
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              // Description field
              TextField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: "Description",
                  prefixIcon: const Icon(Icons.description),
                  errorText: _descriptionError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Amount field
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: "Amount",
                  prefixIcon: const Icon(Icons.currency_rupee),
                  errorText: _amountError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Category dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                items: widget.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedCategory = v;
                    _categoryError = null;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Category",
                  prefixIcon: const Icon(Icons.category),
                  errorText: _categoryError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Date and Time Picker
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Date: ${DateFormat('dd MMM yyyy').format(_selectedDate)}", // shows date and time
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      // Pick Date
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate == null) return;

                      // Combine date and time
                      setState(() {
                        _selectedDate = DateTime(
                          pickedDate.year,
                          pickedDate.month,
                          pickedDate.day,
                        );
                      });
                    },
                    child: const Text("Change Date"),
                  ),
                ],
              ),

              // Income / Expense switch
              const SizedBox(height: 20),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text("Save"),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
