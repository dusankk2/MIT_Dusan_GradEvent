/// Validatori formi u skladu sa zahtevima bezbednosti naloga i unosa.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String? requiredField(String? value, {String label = 'Polje'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label je obavezno';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Unesite e-mail adresu';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Unesite ispravnu e-mail adresu';
    }
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return 'Unesite lozinku';
    }
    if (value.length < minLength) {
      return 'Lozinka mora imati najmanje $minLength karaktera';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    final baseError = password(value);
    if (baseError != null) return baseError;
    if (value != originalPassword) {
      return 'Lozinke se ne poklapaju';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int length, {
    String label = 'Polje',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$label je obavezno';
    }
    if (value.trim().length < length) {
      return '$label mora imati najmanje $length karaktera';
    }
    return null;
  }
}
