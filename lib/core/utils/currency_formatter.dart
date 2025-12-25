class CurrencyFormatter {
  static String formatAmount(String amount) {
    if (amount.isEmpty) return '0';
    
    List<String> parts = amount.split('.');
    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? '.${parts[1]}' : '';

    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    integerPart = integerPart.replaceAllMapped(reg, (Match m) => '${m[1]},');

    return integerPart + decimalPart;
  }
}

