class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email é obrigatório';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Email inválido';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Senha é obrigatória';
    }
    if (value.length < 6) {
      return 'Senha deve ter no mínimo 6 caracteres';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nome é obrigatório';
    }
    if (value.length < 2 || value.length > 120) {
      return 'Nome deve ter entre 2 e 120 caracteres';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value != null && value.isNotEmpty) {
      final phoneRegex = RegExp(r'^\+?[0-9\s-]{10,20}$');
      if (!phoneRegex.hasMatch(value)) {
        return 'Telefone inválido';
      }
    }
    return null;
  }

  static String? validateCPF(String? value) {
    if (value != null && value.isNotEmpty) {
      // Remove non-numeric characters
      final cpf = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (cpf.length != 11) {
        return 'CPF deve ter 11 dígitos';
      }
    }
    return null;
  }

  static String? validateInstagram(String? value) {
    if (value != null && value.isNotEmpty) {
      final instagramRegex = RegExp(r'^[a-zA-Z0-9_.]{3,30}$');
      if (!instagramRegex.hasMatch(value)) {
        return 'Instagram inválido (3-30 caracteres, apenas letras, números, _ e .)';
      }
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName é obrigatório';
    }
    return null;
  }

  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Título é obrigatório';
    }
    if (value.length < 3 || value.length > 120) {
      return 'Título deve ter entre 3 e 120 caracteres';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Descrição é obrigatória';
    }
    if (value.length < 10 || value.length > 5000) {
      return 'Descrição deve ter entre 10 e 5000 caracteres';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Preço é obrigatório';
    }
    final price = double.tryParse(value);
    if (price == null || price < 0) {
      return 'Preço inválido';
    }
    return null;
  }

  static String? validateBio(String? value) {
    if (value != null && value.length > 500) {
      return 'Bio deve ter no máximo 500 caracteres';
    }
    return null;
  }
}
