import '../config/app_constants.dart';

class Validators {
  // Validar email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'El email es requerido';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Ingresa un email válido';
    }
    
    return null;
  }

  // Validar contraseña
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }
    
    if (value.length < AppConstants.minPasswordLength) {
      return 'La contraseña debe tener al menos ${AppConstants.minPasswordLength} caracteres';
    }
    
    return null;
  }

  // Validar confirmación de contraseña
  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    
    if (value != password) {
      return 'Las contraseñas no coinciden';
    }
    
    return null;
  }

  // Validar nombre
  static String? name(String? value) {
    if (value == null || value.isEmpty) {
      return 'El nombre es requerido';
    }
    
    if (value.length > AppConstants.maxNameLength) {
      return 'El nombre es demasiado largo';
    }
    
    return null;
  }

  // Validar edad
  static String? age(String? value) {
    if (value == null || value.isEmpty) {
      return 'La edad es requerida';
    }
    
    final age = int.tryParse(value);
    
    if (age == null) {
      return 'Ingresa una edad válida';
    }
    
    if (age < AppConstants.minAge) {
      return 'Debes ser mayor de edad';
    }
    
    if (age > 100) {
      return 'Ingresa una edad válida';
    }
    
    return null;
  }

  // Validar precio
  static String? price(String? value) {
    if (value == null || value.isEmpty) {
      return 'El precio es requerido';
    }
    
    final price = double.tryParse(value);
    
    if (price == null) {
      return 'Ingresa un precio válido';
    }
    
    if (price <= 0) {
      return 'El precio debe ser mayor a 0';
    }
    
    return null;
  }

  // Validar descripción
  static String? description(String? value) {
    if (value == null || value.isEmpty) {
      return 'La descripción es requerida';
    }
    
    if (value.length < 20) {
      return 'La descripción debe tener al menos 20 caracteres';
    }
    
    if (value.length > AppConstants.maxDescriptionLength) {
      return 'La descripción es demasiado larga';
    }
    
    return null;
  }

  // Validar campo requerido
  static String? required(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }
    
    return null;
  }

  // Validar número de teléfono (básico)
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'El teléfono es requerido';
    }
    
    final phoneRegex = RegExp(r'^[0-9]{10}$');
    
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s-]'), ''))) {
      return 'Ingresa un teléfono válido de 10 dígitos';
    }
    
    return null;
  }
}

