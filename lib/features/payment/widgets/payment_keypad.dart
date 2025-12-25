import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class PaymentKeypad extends StatelessWidget {
  final Function(String) onKeyTap;
  final VoidCallback onBackspace;

  const PaymentKeypad({
    super.key,
    required this.onKeyTap,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    const double baseFontSize = 16.0;
    const double keypadFontSize = baseFontSize * 2; // Reduced by 2x (from 4x)

    final List<String> keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '.', '0', 'backspace'
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.2,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];

        return InkWell(
          onTap: () {
            if (key == 'backspace') {
              onBackspace();
            } else {
              onKeyTap(key);
            }
          },
          child: Center(
            child: key == 'backspace'
                ? const Icon(Icons.backspace_outlined, size: 40, color: AppTheme.white)
                : Text(
                    key,
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontFamily: AppTheme.keypadFont,
                      fontSize: keypadFontSize,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

