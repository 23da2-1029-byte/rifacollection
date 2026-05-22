class Helpers {
  static String formatPrice(double price) {
    return '\$$price';
  }

  static String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static List<String> getSizeList(String productCategory) {
    switch (productCategory.toLowerCase()) {
      case 'women':
      case 'men':
        return ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
      case 'kids':
        return ['2-3Y', '4-5Y', '6-7Y', '8-9Y', '10-12Y'];
      case 'accessories':
        return ['One Size'];
      default:
        return ['One Size'];
    }
  }
}
