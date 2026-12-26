import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';

/// DTO mapping a row from `public.v_category_monthly_spending`.
final class CategorySpendingDto {
  const CategorySpendingDto({
    required this.categoryId,
    required this.categoryName,
    required this.transactionCount,
    required this.totalSpent,
  });

  factory CategorySpendingDto.fromJson(Map<String, dynamic> json) {
    final countRaw = json['transaction_count'];
    final transactionCount = switch (countRaw) {
      final int value => value,
      final num value => value.toInt(),
      final String value => int.tryParse(value.trim()) ?? 0,
      _ => 0,
    };

    return CategorySpendingDto(
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      transactionCount: transactionCount,
      totalSpent: DecimalParser.parse(
        json['total_spent'],
        fallback: Decimal.zero,
      ),
    );
  }

  final String categoryId;
  final String categoryName;
  final int transactionCount;
  final Decimal totalSpent;

  CategorySpendingItem toDomain() {
    return CategorySpendingItem(
      categoryId: categoryId,
      categoryName: categoryName,
      transactionCount: transactionCount,
      totalSpent: totalSpent,
      sharePercentage: Decimal.zero,
    );
  }
}
