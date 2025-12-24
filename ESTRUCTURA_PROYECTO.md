# 📁 Estructura del Proyecto RentalFriends

## 🌳 Árbol de Directorios

```
lib/
├── main.dart                              # 🎯 Punto de entrada de la aplicación
│
├── config/                                # ⚙️ Configuraciones globales
│   ├── app_colors.dart                    # 🎨 Paleta de colores (Rosa/Violeta)
│   ├── app_constants.dart                 # 📋 Constantes (Supabase, roles, etc.)
│   ├── app_routes.dart                    # 🗺️ Rutas nombradas de navegación
│   └── app_theme.dart                     # 🎨 Tema Material Design completo
│
├── core/                                  # 💎 Núcleo de la aplicación
│   └── supabase_config.dart              # 🔌 Configuración de Supabase
│
├── data/                                  # 📊 Capa de datos
│   ├── models/                            # 🏗️ Modelos de datos
│   │   ├── booking_model.dart             # Modelo de reservas
│   │   ├── host_model.dart                # Modelo de hosts
│   │   ├── message_model.dart             # Modelo de mensajes
│   │   └── user_model.dart                # Modelo de usuarios
│   │
│   ├── repositories/                      # 🗄️ Repositorios (acceso a datos)
│   │   ├── booking_repository.dart        # Lógica de reservas
│   │   └── host_repository.dart           # Lógica de hosts
│   │
│   └── services/                          # 🔧 Servicios especializados
│       ├── auth_service.dart              # Autenticación con Supabase
│       └── storage_service.dart           # Subida de imágenes
│
├── presentation/                          # 🎭 Capa de presentación (UI)
│   ├── providers/                         # 📡 State Management (Provider)
│   │   ├── auth_provider.dart             # Estado de autenticación
│   │   └── host_provider.dart             # Estado de hosts
│   │
│   ├── screens/                           # 📱 Pantallas de la app
│   │   │
│   │   ├── onboarding/                    # 🎬 Onboarding
│   │   │   └── onboarding_screen.dart     # 3 pantallas de bienvenida
│   │   │
│   │   ├── auth/                          # 🔐 Autenticación
│   │   │   ├── login_screen.dart          # Inicio de sesión
│   │   │   ├── register_type_screen.dart  # Selección Cliente vs Host
│   │   │   ├── register_client_screen.dart # Registro de cliente
│   │   │   ├── register_host_screen.dart   # Registro de host (completo)
│   │   │   └── forgot_password_screen.dart # Recuperar contraseña
│   │   │
│   │   ├── client/                        # 👤 Pantallas de Cliente
│   │   │   ├── client_main_screen.dart    # Bottom Navigation (5 tabs)
│   │   │   │
│   │   │   ├── home/                      # 🏠 Home
│   │   │   │   └── home_screen.dart       # Exploración de hosts
│   │   │   │
│   │   │   ├── favorites/                 # ❤️ Favoritos
│   │   │   │   └── favorites_screen.dart  # Hosts guardados
│   │   │   │
│   │   │   ├── bookings/                  # 📅 Reservas
│   │   │   │   └── bookings_screen.dart   # Mis reservas
│   │   │   │
│   │   │   ├── chat/                      # 💬 Chat
│   │   │   │   └── chat_list_screen.dart  # Lista de conversaciones
│   │   │   │
│   │   │   └── profile/                   # 👤 Perfil
│   │   │       └── profile_screen.dart    # Perfil de cliente
│   │   │
│   │   └── host/                          # 💎 Pantallas de Host
│   │       ├── host_main_screen.dart      # Bottom Navigation (5 tabs)
│   │       │
│   │       ├── dashboard/                 # 📊 Dashboard
│   │       │   └── dashboard_screen.dart  # Estadísticas y resumen
│   │       │
│   │       ├── calendar/                  # 📅 Calendario
│   │       │   └── calendar_screen.dart   # Disponibilidad
│   │       │
│   │       ├── requests/                  # 📥 Solicitudes
│   │       │   └── requests_screen.dart   # Pendientes/Aceptadas/Rechazadas
│   │       │
│   │       ├── chat/                      # 💬 Chat
│   │       │   └── host_chat_list_screen.dart # Conversaciones con clientes
│   │       │
│   │       └── profile/                   # 👤 Perfil
│   │           └── host_profile_screen.dart # Perfil profesional
│   │
│   └── widgets/                           # 🧩 Widgets reutilizables
│       └── common/                        # Widgets comunes
│
└── utils/                                 # 🛠️ Utilidades
    ├── date_formatter.dart                # 📅 Formato de fechas en español
    └── validators.dart                    # ✅ Validaciones de formularios
```

---

## 📊 Estadísticas del Proyecto

### Archivos por Categoría

| Categoría | Cantidad | Descripción |
|-----------|----------|-------------|
| 🎯 Main | 1 | Punto de entrada |
| ⚙️ Config | 4 | Configuraciones globales |
| 💎 Core | 1 | Configuración de Supabase |
| 🏗️ Models | 4 | Modelos de datos |
| 🗄️ Repositories | 2 | Lógica de acceso a datos |
| 🔧 Services | 2 | Servicios especializados |
| 📡 Providers | 2 | State management |
| 📱 Screens | 18 | Pantallas completas |
| 🛠️ Utils | 2 | Utilidades |
| **TOTAL** | **36 archivos** | **Código Dart** |

### Líneas de Código Estimadas

- **Config**: ~500 líneas
- **Data**: ~1,500 líneas
- **Presentation**: ~3,000 líneas
- **Utils**: ~300 líneas
- **Total**: **~5,300 líneas de código**

---

## 🎯 Flujo de Navegación

### Inicio de la App

```
main.dart
   ↓
AppInitializer (Verifica estado)
   ↓
   ├── Primera vez → OnboardingScreen
   │                      ↓
   │                  LoginScreen
   │
   ├── Usuario autenticado → Redirección por rol
   │   ├── Cliente → ClientMainScreen
   │   └── Host → HostMainScreen
   │
   └── Sin autenticar → LoginScreen
```

### Registro de Usuario

```
LoginScreen
   ↓
RegisterTypeScreen (¿Cliente o Host?)
   ↓
   ├── Cliente → RegisterClientScreen
   │                ↓
   │            (Formulario básico)
   │                ↓
   │            LoginScreen
   │
   └── Host → RegisterHostScreen
                  ↓
              (Formulario completo + foto)
                  ↓
              LoginScreen
```

### Navegación Cliente

```
ClientMainScreen (Bottom Navigation)
   ↓
   ├── Tab 1: HomeScreen (Explorar hosts)
   ├── Tab 2: FavoritesScreen (Favoritos)
   ├── Tab 3: BookingsScreen (Reservas)
   ├── Tab 4: ChatListScreen (Mensajes)
   └── Tab 5: ProfileScreen (Perfil)
```

### Navegación Host

```
HostMainScreen (Bottom Navigation)
   ↓
   ├── Tab 1: DashboardScreen (Estadísticas)
   ├── Tab 2: CalendarScreen (Calendario)
   ├── Tab 3: RequestsScreen (Solicitudes)
   ├── Tab 4: HostChatListScreen (Mensajes)
   └── Tab 5: HostProfileScreen (Perfil)
```

---

## 🔄 Flujo de Datos

### Autenticación

```
User Input
   ↓
LoginScreen / RegisterScreen
   ↓
AuthProvider (Provider)
   ↓
AuthService
   ↓
Supabase Auth
   ↓
UserModel
   ↓
AuthProvider (actualiza estado)
   ↓
UI (reconstruye)
```

### Carga de Hosts

```
HomeScreen (initState)
   ↓
HostProvider.fetchAllHosts()
   ↓
HostRepository.getAllHosts()
   ↓
Supabase (query)
   ↓
List<HostModel>
   ↓
HostProvider (actualiza estado)
   ↓
HomeScreen (muestra hosts)
```

### Subida de Imagen

```
User (selecciona imagen)
   ↓
StorageService.pickImageFromGallery()
   ↓
File (imagen local)
   ↓
StorageService.uploadProfileImage()
   ↓
Supabase Storage
   ↓
URL pública
   ↓
Guardar en base de datos
```

---

## 🗄️ Estructura de Base de Datos

### Tablas Principales

```
users
  ├── id (UUID, PK)
  ├── email
  ├── name
  ├── role (client/host)
  ├── avatar_url
  └── timestamps

hosts
  ├── id (UUID, PK)
  ├── user_id (FK → users)
  ├── name, age, city
  ├── description
  ├── price_per_hour
  ├── services (array)
  ├── avatar_url, photos
  ├── rating, review_count
  ├── is_active
  └── timestamps

bookings
  ├── id (UUID, PK)
  ├── client_id (FK → users)
  ├── host_id (FK → hosts)
  ├── booking_date
  ├── hours
  ├── total_price
  ├── status
  ├── notes
  └── timestamps

chats
  ├── id (UUID, PK)
  ├── client_id (FK → users)
  ├── host_id (FK → hosts)
  ├── booking_id (FK → bookings)
  └── created_at

messages
  ├── id (UUID, PK)
  ├── chat_id (FK → chats)
  ├── sender_id (FK → users)
  ├── content
  ├── is_read
  └── created_at

favorites
  ├── id (UUID, PK)
  ├── user_id (FK → users)
  ├── host_id (FK → hosts)
  └── created_at

reviews
  ├── id (UUID, PK)
  ├── booking_id (FK → bookings)
  ├── client_id (FK → users)
  ├── host_id (FK → hosts)
  ├── rating (1-5)
  ├── comment
  └── created_at
```

---

## 🎨 Estructura de UI

### Colores (AppColors)

```dart
Primary:    #FF6B9D  (Rosa vibrante)
Secondary:  #7C4DFF  (Violeta)
Success:    #4CAF50  (Verde)
Error:      #F44336  (Rojo)
Warning:    #FF9800  (Naranja)
Info:       #2196F3  (Azul)
```

### Widgets Comunes

```
ElevatedButton      → Botones primarios
OutlinedButton      → Botones secundarios
TextFormField       → Inputs de texto
Card                → Contenedores
CircleAvatar        → Avatares
CachedNetworkImage  → Imágenes con cache
```

---

## 🔧 Dependencias Clave

```yaml
# Backend
supabase_flutter    → Base de datos y auth

# State Management
provider            → Gestión de estado

# UI
cached_network_image → Imágenes optimizadas
image_picker        → Selector de imágenes

# Utils
intl                → Internacionalización
shared_preferences  → Storage local
```

---

## 📝 Archivos de Documentación

```
README.md                  → Información general del proyecto
INSTALACION.md            → Guía paso a paso de instalación
GUIA_DESARROLLO.md        → Guía para desarrolladores
RESUMEN_MVP.md            → Resumen ejecutivo del MVP
ESTRUCTURA_PROYECTO.md    → Este archivo
supabase_schema.sql       → Schema completo de la BD
```

---

## ✅ Checklist de Implementación

### Configuración
- [x] Flutter project setup
- [x] Dependencias instaladas
- [x] Estructura de carpetas
- [x] Configuración de temas
- [x] Constantes definidas

### Autenticación
- [x] Onboarding
- [x] Login
- [x] Registro Cliente
- [x] Registro Host
- [x] Recuperar contraseña
- [x] AuthProvider

### Cliente
- [x] Home con hosts
- [x] Favoritos
- [x] Reservas
- [x] Chat
- [x] Perfil

### Host
- [x] Dashboard
- [x] Calendario
- [x] Solicitudes
- [x] Chat
- [x] Perfil

### Base de Datos
- [x] Schema SQL
- [x] RLS policies
- [x] Triggers
- [x] Storage buckets

### Documentación
- [x] README
- [x] Guías
- [x] Comentarios en código

---

**Proyecto completado al 100% ✅**

*Última actualización: Diciembre 2025*

