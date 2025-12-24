# 🚀 Guía de Desarrollo - RentalFriends

## 📁 Estructura del Proyecto

### Organización por Capas

```
lib/
├── config/                    # Configuraciones globales
│   ├── app_colors.dart       # Paleta de colores
│   ├── app_constants.dart    # Constantes de la app
│   ├── app_routes.dart       # Rutas nombradas
│   └── app_theme.dart        # Tema de Material Design
│
├── core/                     # Núcleo de la aplicación
│   └── supabase_config.dart # Configuración de Supabase
│
├── data/                     # Capa de datos
│   ├── models/              # Modelos de datos
│   │   ├── user_model.dart
│   │   ├── host_model.dart
│   │   ├── booking_model.dart
│   │   └── message_model.dart
│   ├── repositories/        # Repositorios
│   │   ├── host_repository.dart
│   │   └── booking_repository.dart
│   └── services/           # Servicios
│       ├── auth_service.dart
│       └── storage_service.dart
│
├── presentation/            # Capa de presentación
│   ├── providers/          # State Management (Provider)
│   │   ├── auth_provider.dart
│   │   └── host_provider.dart
│   ├── screens/           # Pantallas
│   │   ├── onboarding/
│   │   ├── auth/
│   │   ├── client/
│   │   └── host/
│   └── widgets/          # Widgets reutilizables
│       └── common/
│
└── utils/               # Utilidades
    ├── validators.dart   # Validaciones de formularios
    └── date_formatter.dart # Formato de fechas
```

## 🎯 Principios de Arquitectura

### 1. Separación por Capas

- **Config**: Configuraciones y constantes
- **Core**: Lógica central (Supabase)
- **Data**: Modelos, repositorios y servicios
- **Presentation**: UI, providers y widgets
- **Utils**: Utilidades y helpers

### 2. State Management con Provider

```dart
// Usar Provider para inyección de dependencias
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => HostProvider()),
  ],
  child: MaterialApp(...),
)

// Consumir el estado
final authProvider = context.watch<AuthProvider>();

// Llamar métodos sin rebuild
context.read<AuthProvider>().signOut();
```

### 3. Modelos de Datos

Todos los modelos deben tener:
- Constructor con parámetros nombrados
- `fromJson()` factory constructor
- `toJson()` método
- `copyWith()` método

```dart
class UserModel {
  final String id;
  final String name;
  
  UserModel({required this.id, required this.name});
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
  
  UserModel copyWith({String? id, String? name}) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}
```

## 🔐 Autenticación y Roles

### Flujo de Autenticación

1. **Onboarding** (primera vez)
2. **Selección de tipo de registro**
   - Cliente: Formulario básico
   - Host: Formulario completo + foto
3. **Login**
4. **Redirección según rol**
   - Cliente → `ClientMainScreen`
   - Host → `HostMainScreen`

### Verificar Rol del Usuario

```dart
final authProvider = context.watch<AuthProvider>();

if (authProvider.isClient) {
  // Lógica para cliente
} else if (authProvider.isHost) {
  // Lógica para host
}
```

## 📱 Navegación

### Named Routes

```dart
// Navegar a una pantalla
Navigator.pushNamed(context, AppRoutes.login);

// Reemplazar stack
Navigator.pushReplacementNamed(context, AppRoutes.clientHome);

// Limpiar stack completo
Navigator.pushNamedAndRemoveUntil(
  context, 
  AppRoutes.login,
  (route) => false,
);
```

### Bottom Navigation

Cada rol tiene su propia navegación:

**Cliente:**
- Home
- Favoritos
- Reservas
- Chat
- Perfil

**Host:**
- Dashboard
- Calendario
- Solicitudes
- Chat
- Perfil

## 🎨 UI y Diseño

### Colores

```dart
// Usar colores definidos en AppColors
AppColors.primary        // Rosa principal
AppColors.secondary      // Violeta
AppColors.success        // Verde
AppColors.error          // Rojo
AppColors.textPrimary    // Negro texto
AppColors.textSecondary  // Gris texto
```

### Temas

El tema está definido en `AppTheme.lightTheme` y ya incluye:
- AppBar personalizado
- Botones con estilo
- Inputs con border radius
- Cards con elevación y border radius

### Widgets Comunes

```dart
// Botón primario
ElevatedButton(
  onPressed: () {},
  child: const Text('Aceptar'),
)

// Botón secundario
OutlinedButton(
  onPressed: () {},
  child: const Text('Cancelar'),
)

// Input de texto
TextFormField(
  decoration: InputDecoration(
    labelText: 'Email',
    prefixIcon: Icon(Icons.email),
  ),
  validator: Validators.email,
)
```

## 🗄️ Base de Datos (Supabase)

### Conexión

```dart
// Ya está configurado en SupabaseConfig
final client = SupabaseConfig.client;
final auth = SupabaseConfig.auth;
```

### Queries

```dart
// SELECT
final data = await SupabaseConfig.hosts
    .select()
    .eq('is_active', true)
    .order('created_at');

// INSERT
await SupabaseConfig.users.insert({
  'name': 'Juan',
  'email': 'juan@mail.com',
});

// UPDATE
await SupabaseConfig.hosts
    .update({'is_active': false})
    .eq('id', hostId);

// DELETE
await SupabaseConfig.favorites
    .delete()
    .eq('id', favoriteId);
```

### Autenticación

```dart
// Sign up
await SupabaseConfig.auth.signUp(
  email: email,
  password: password,
);

// Sign in
await SupabaseConfig.auth.signInWithPassword(
  email: email,
  password: password,
);

// Sign out
await SupabaseConfig.auth.signOut();

// Usuario actual
final user = SupabaseConfig.auth.currentUser;
```

### Storage

```dart
// Subir imagen
final storageService = StorageService();
final imageUrl = await storageService.uploadProfileImage(
  userId: userId,
  imageFile: imageFile,
);

// Seleccionar imagen
final image = await storageService.pickImageFromGallery();
```

## ✅ Validaciones

Usar los validadores en `utils/validators.dart`:

```dart
TextFormField(
  validator: Validators.email,      // Validar email
  validator: Validators.password,   // Validar contraseña
  validator: Validators.name,       // Validar nombre
  validator: Validators.age,        // Validar edad
  validator: Validators.price,      // Validar precio
  validator: (value) => Validators.confirmPassword(
    value, 
    passwordController.text,
  ),
)
```

## 📅 Formato de Fechas

Usar `DateFormatter` para fechas en español:

```dart
DateFormatter.formatShort(date);       // 22 Dic 2025
DateFormatter.formatLong(date);        // 22 de diciembre de 2025
DateFormatter.formatWithDay(date);     // Lun 22 Dic
DateFormatter.formatTime(date);        // 14:30
DateFormatter.formatDateTime(date);    // 22 Dic 2025, 14:30
DateFormatter.formatRelative(date);    // Hace 5 minutos
```

## 🚨 Manejo de Errores

### Try-Catch Pattern

```dart
try {
  await authProvider.signIn(email: email, password: password);
  // Éxito
} catch (e) {
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error: $e'),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
```

### Loading States

```dart
bool _isLoading = false;

setState(() => _isLoading = true);
try {
  // Operación async
} finally {
  if (mounted) {
    setState(() => _isLoading = false);
  }
}

// En el widget
ElevatedButton(
  onPressed: _isLoading ? null : _handleAction,
  child: _isLoading
      ? CircularProgressIndicator()
      : Text('Aceptar'),
)
```

## 🔧 Desarrollo

### Hot Reload

```bash
# En el terminal
r  # Hot reload
R  # Hot restart
q  # Quit
```

### Comandos Útiles

```bash
# Instalar dependencias
flutter pub get

# Limpiar build
flutter clean

# Analizar código
flutter analyze

# Formatear código
dart format lib/

# Ejecutar app
flutter run

# Ejecutar en dispositivo específico
flutter run -d <device-id>

# Ver dispositivos
flutter devices
```

## 📦 Agregar Nuevas Dependencias

```bash
flutter pub add nombre_paquete
```

Luego ejecutar:
```bash
flutter pub get
```

## 🧪 Testing (Futuro)

```dart
// tests/widget_test.dart
testWidgets('Login screen test', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());
  
  expect(find.text('Iniciar Sesión'), findsOneWidget);
  expect(find.byType(TextFormField), findsNWidgets(2));
});
```

## 🚀 Deployment

### Android

```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## 📝 Buenas Prácticas

1. **Usar const siempre que sea posible**
   ```dart
   const Text('Hello');
   const SizedBox(height: 16);
   ```

2. **Null Safety**
   ```dart
   String? nullableValue;
   String nonNullable = nullableValue ?? 'default';
   ```

3. **Async/Await**
   ```dart
   Future<void> fetchData() async {
     final data = await repository.getData();
   }
   ```

4. **Mounted check**
   ```dart
   if (mounted) {
     setState(() {});
   }
   ```

5. **Dispose controllers**
   ```dart
   @override
   void dispose() {
     _controller.dispose();
     super.dispose();
   }
   ```

## 🐛 Debug

### Print Statements

```dart
debugPrint('User: ${user.name}');
```

### DevTools

```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 📚 Recursos

- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [Material Design](https://m3.material.io/)

---

**¡Feliz desarrollo! 🎉**

