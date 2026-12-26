import 'package:material_ui/material_ui.dart';

/// Standard rounded card container used across Kakeibo modules.
class KakeiboCard extends StatelessWidget {
  const KakeiboCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: borderColor ??
            Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.65),
      ),
    );

    final content = Padding(
      padding: padding,
      child: child,
    );

    return Card(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap != null ? InkWell(onTap: onTap, child: content) : content,
    );
  }
}
