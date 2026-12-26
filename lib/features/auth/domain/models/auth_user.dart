/// Authenticated Kakeibo user summary.
final class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.fullName,
  });

  final String id;
  final String email;
  final String? fullName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthUser &&
            other.id == id &&
            other.email == email &&
            other.fullName == fullName);
  }

  @override
  int get hashCode => Object.hash(id, email, fullName);
}

/// Outcome returned when creating a new user account.
enum AuthSignUpOutcome {
  signedIn,
  emailConfirmationRequired,
}
