/// The shortest password that is accepted (TaskNest requirements §3, `LoginRequest.password` minLength).
const int minPasswordLength = 8;

/// One `@`, no spaces, and a dot in the domain: `local@domain.tld`.
final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// The message for an unusable [email], or `null` when it can be used. Surrounding spaces are ignored.
String? emailError(String email) =>
    _emailPattern.hasMatch(email.trim()) ? null : 'Enter a valid email';

/// The message for an unusable [password], or `null` when it can be used. A password is never trimmed.
String? passwordError(String password) =>
    password.length < minPasswordLength ? 'Minimum 8 characters' : null;
