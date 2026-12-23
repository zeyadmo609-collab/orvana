class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك أدخل البريد الإلكتروني أو رقم الهاتف';
    }
    final text = value.trim();
    final isEmail = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(text);
    final isPhone = RegExp(r'^[0-9]{10,15}$').hasMatch(text);
    if (!isEmail && !isPhone) {
      return 'أدخل بريد إلكتروني أو رقم هاتف صحيح';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'من فضلك أدخل كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك أدخل $label';
    }
    return null;
  }
}