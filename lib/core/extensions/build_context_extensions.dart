import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Convenience [BuildContext] accessors for theme tokens, viewport metrics, and
/// consistent snackbar feedback.
extension KakeiboContextX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  KakeiboColors get kakeiboColors =>
      theme.extension<KakeiboColors>() ?? KakeiboColors.light;

  Size get viewportSize => MediaQuery.sizeOf(this);

  void showAppSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void showErrorSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(this);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: colorScheme.onErrorContainer),
          ),
          backgroundColor: colorScheme.errorContainer,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
