abstract final class Formatters {
  static String money(double value) => '₹${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)}';

  static String shortDate(DateTime date) {
    const months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
