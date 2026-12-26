import 'package:decimal/decimal.dart';

/// Monthly expense aggregation per category sourced from
/// `public.v_category_monthly_spending`.
final class CategorySpendingItem {
  const CategorySpendingItem({
    required this.categoryId,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
    required this.sharePercentage,
  });

  final String categoryId;
  final String categoryName;
  final int transactionCount;
  final Decimal totalSpent;
  final Decimal sharePercentage;

  CategorySpendingItem copyWith({
    Decimal? sharePercentage,
  }) {
    return CategorySpendingItem(
      categoryId: categoryId,
      categoryName: categoryName,
      transactionCount: transactionCount,
      totalSpent: totalSpent,
      sharePercentage: sharePercentage ?? this.sharePercentage,
    );
  }
}
