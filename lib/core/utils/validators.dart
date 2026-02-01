/// Form validation utilities
library;

/// Validators for form fields
class Validators {
  Validators._();

  /// Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Email is optional in most cases
    }
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Required field validation
  static String? required(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Phone number validation (Indian format)
  static String? phone(String? value, {bool isRequired = true}) {
    if (value == null || value.isEmpty) {
      return isRequired ? 'Phone number is required' : null;
    }
    // Remove spaces and dashes
    final cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');
    // Check for valid Indian phone number (10 digits, optionally with +91)
    final regex = RegExp(r'^(\+91)?[6-9]\d{9}$');
    if (!regex.hasMatch(cleaned)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  /// STB number validation
  static String? stbNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'STB number is required';
    }
    if (value.length < 4) {
      return 'STB number must be at least 4 characters';
    }
    return null;
  }

  /// Numeric amount validation
  static String? amount(String? value, {bool isRequired = true}) {
    if (value == null || value.isEmpty) {
      return isRequired ? 'Amount is required' : null;
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number';
    }
    if (number < 0) {
      return 'Amount cannot be negative';
    }
    return null;
  }

  /// Positive amount validation
  static String? positiveAmount(String? value) {
    final amountError = amount(value);
    if (amountError != null) return amountError;
    
    final number = double.parse(value!);
    if (number <= 0) {
      return 'Amount must be greater than zero';
    }
    return null;
  }

  /// Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  /// Password strength checker
  static PasswordStrength passwordStrength(String password) {
    if (password.length < 8) return PasswordStrength.weak;
    
    int score = 0;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
    
    if (score <= 2) return PasswordStrength.weak;
    if (score <= 3) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  /// Confirm password validation
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Username validation
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    if (value.length < 4) {
      return 'Username must be at least 4 characters';
    }
    final regex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!regex.hasMatch(value)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null;
  }

  /// Address validation
  static String? address(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Address is required';
    }
    if (value.length < 10) {
      return 'Please enter a complete address';
    }
    return null;
  }
}

/// Password strength levels
enum PasswordStrength {
  weak,
  medium,
  strong;

  String get displayName => switch (this) {
    PasswordStrength.weak => 'Weak',
    PasswordStrength.medium => 'Medium',
    PasswordStrength.strong => 'Strong',
  };
}
