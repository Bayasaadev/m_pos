import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';

class AmountDisplay extends StatelessWidget {
  final String amount;

  const AmountDisplay({
    super.key,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    const double baseFontSize = 16.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Дүн оруулна уу',
          style: TextStyle(
            color: AppTheme.primaryGreen,
            fontFamily: AppTheme.textFont,
            fontSize: baseFontSize,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start, // Align to top to "elevate" ₮
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8.0), // Fine-tune elevation
              child: Text(
                '\u20AE', // Unicode for ₮
                style: TextStyle(
                  color: AppTheme.white,
                  fontFamily: 'sans-serif', // Use system font for the symbol
                  fontSize: baseFontSize * 2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                alignment: Alignment.center,
                fit: BoxFit.scaleDown,
                child:           Text(
            CurrencyFormatter.formatAmount(amount),
            style: const TextStyle(
                    color: AppTheme.white,
                    fontFamily: AppTheme.keypadFont,
                    fontSize: baseFontSize * 4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

