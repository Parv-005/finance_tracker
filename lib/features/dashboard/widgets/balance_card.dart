import 'package:flutter/material.dart';

class BalanceCard extends StatelessWidget {
  final String balance;
  final String income;
  final String expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dark mode: use deeper, richer colors (primaryContainer base)
    // Light mode: use vibrant primary colors
    final gradientColors = isDark
        ? [
            colorScheme.primaryContainer,
            colorScheme.primaryContainer.withValues(alpha: 0.85),
            colorScheme.primaryContainer.withValues(alpha: 0.65),
          ]
        : [
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.8),
            colorScheme.primary.withValues(alpha: 0.6),
          ];

    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.4)
        : colorScheme.primary.withValues(alpha: 0.3);

    final textColor = isDark ? colorScheme.onPrimaryContainer : Colors.white;
    final subtitleColor =
        isDark ? colorScheme.onPrimaryContainer.withValues(alpha: 0.8) : Colors.white70;
    final dividerColor =
        isDark ? colorScheme.onPrimaryContainer.withValues(alpha: 0.2) : Colors.white24;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: textColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Net Balance",
                style: TextStyle(
                  color: subtitleColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            balance,
            style: TextStyle(
              color: textColor,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          Divider(color: dividerColor, height: 32),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_upward,
                          size: 16,
                          color: isDark
                              ? Colors.greenAccent
                              : Colors.green[200],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Income",
                          style: TextStyle(
                              color: subtitleColor, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      income,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: dividerColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.arrow_downward,
                            size: 16,
                            color: isDark
                                ? Colors.redAccent
                                : Colors.red[200],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Expenses",
                            style: TextStyle(
                                color: subtitleColor, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        expense,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
