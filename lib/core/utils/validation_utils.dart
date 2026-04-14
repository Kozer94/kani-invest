import 'package:flutter/material.dart';

class ValidationUtils {
  // Email Validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    
    return null;
  }

  // Password Validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    
    if (value.length < 8) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
    }
    
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'كلمة المرور يجب أن تحتوي على حرف صغير واحد على الأقل';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    }
    
    return null;
  }

  // Confirm Password Validation
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'تأكيد كلمة المرور مطلوب';
    }
    
    if (value != password) {
      return 'كلمات المرور غير متطابقة';
    }
    
    return null;
  }

  // Phone Validation
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    
    final phoneRegex = RegExp(r'^[+]?[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'رقم الهاتف غير صحيح';
    }
    
    return null;
  }

  // Name Validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'الاسم مطلوب';
    }
    
    if (value.length < 3) {
      return 'الاسم يجب أن يكون 3 أحرف على الأقل';
    }
    
    if (value.length > 50) {
      return 'الاسم يجب أن لا يتجاوز 50 حرف';
    }
    
    final nameRegex = RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$');
    if (!nameRegex.hasMatch(value)) {
      return 'الاسم يجب أن يحتوي على أحرف فقط';
    }
    
    return null;
  }

  // Required Field Validation
  static String? validateRequired(String? value, {String fieldName = 'هذا الحقل'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName مطلوب';
    }
    
    return null;
  }

  // Number Validation
  static String? validateNumber(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) {
      return 'الرقم مطلوب';
    }
    
    final number = double.tryParse(value);
    if (number == null) {
      return 'القيمة يجب أن تكون رقماً';
    }
    
    if (min != null && number < min) {
      return 'القيمة يجب أن تكون $min أو أكثر';
    }
    
    if (max != null && number > max) {
      return 'القيمة يجب أن تكون $max أو أقل';
    }
    
    return null;
  }

  // Amount Validation
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'المبلغ مطلوب';
    }
    
    final amount = double.tryParse(value);
    if (amount == null) {
      return 'المبلغ يجب أن يكون رقماً';
    }
    
    if (amount <= 0) {
      return 'المبلغ يجب أن يكون أكبر من صفر';
    }
    
    return null;
  }

  // URL Validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return 'الرابط مطلوب';
    }
    
    try {
      final uri = Uri.parse(value);
      if (!uri.hasScheme || !uri.hasAuthority) {
        return 'الرابط غير صحيح';
      }
    } catch (e) {
      return 'الرابط غير صحيح';
    }
    
    return null;
  }

  // Card Number Validation
  static String? validateCardNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم البطاقة مطلوب';
    }
    
    final cardRegex = RegExp(r'^[0-9]{16}$');
    if (!cardRegex.hasMatch(value.replaceAll(RegExp(r'\s'), ''))) {
      return 'رقم البطاقة يجب أن يكون 16 رقماً';
    }
    
    return null;
  }

  // CVV Validation
  static String? validateCVV(String? value) {
    if (value == null || value.isEmpty) {
      return 'الرمز مطلوب';
    }
    
    final cvvRegex = RegExp(r'^[0-9]{3,4}$');
    if (!cvvRegex.hasMatch(value)) {
      return 'الرمز يجب أن يكون 3 أو 4 أرقام';
    }
    
    return null;
  }

  // Expiry Date Validation
  static String? validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'تاريخ الانتهاء مطلوب';
    }
    
    final expiryRegex = RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$');
    if (!expiryRegex.hasMatch(value)) {
      return 'التاريخ يجب أن يكون بالصيغة MM/YY';
    }
    
    final parts = value.split('/');
    final month = int.parse(parts[0]);
    final year = 2000 + int.parse(parts[1]);
    final now = DateTime.now();
    final expiryDate = DateTime(year, month);
    
    if (expiryDate.isBefore(DateTime(now.year, now.month))) {
      return 'البطاقة منتهية الصلاحية';
    }
    
    return null;
  }

  // Generic Field Validation
  static String? validateField(
    String? value, {
    required String fieldName,
    int? minLength,
    int? maxLength,
    bool isRequired = true,
    String? pattern,
  }) {
    if (isRequired && (value == null || value.isEmpty)) {
      return '$fieldName مطلوب';
    }
    
    if (value != null && value.isNotEmpty) {
      if (minLength != null && value.length < minLength) {
        return '$fieldName يجب أن يكون $minLength أحرف على الأقل';
      }
      
      if (maxLength != null && value.length > maxLength) {
        return '$fieldName يجب أن لا يتجاوز $maxLength حرف';
      }
      
      if (pattern != null) {
        final regex = RegExp(pattern);
        if (!regex.hasMatch(value)) {
          return '$fieldName غير صحيح';
        }
      }
    }
    
    return null;
  }

  // Form Validation Helper
  static bool validateForm(GlobalKey<FormState> formKey) {
    if (formKey.currentState == null) return false;
    return formKey.currentState!.validate();
  }

  // Auto-validate Form Fields
  static void autoValidateForm(GlobalKey<FormState> formKey) {
    if (formKey.currentState != null) {
      formKey.currentState!.validate();
    }
  }
}
