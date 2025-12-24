# RentalFriends - MVP

Aplicación móvil de renta de citas desarrollada con Flutter y Supabase.

## 📱 Descripción

RentalFriends es una plataforma que conecta clientes con hosts/acompañantes para eventos, salidas, cenas y experiencias sociales. La aplicación cuenta con dos tipos de usuarios:

- **Clientes**: Pueden explorar hosts, realizar reservas, chatear y gestionar sus citas.
- **Hosts**: Pueden ofrecer sus servicios, gestionar solicitudes, calendario y ganancias.

## 🚀 Características del MVP

### Para Clientes
- ✅ Registro e inicio de sesión
- ✅ Exploración de hosts disponibles
- ✅ Sistema de favoritos
- ✅ Gestión de reservas
- ✅ Chat con hosts
- ✅ Perfil de usuario

### Para Hosts
- ✅ Registro completo con foto y servicios
- ✅ Dashboard con estadísticas
- ✅ Gestión de disponibilidad y calendario
- ✅ Solicitudes (pendientes, aceptadas, rechazadas)
- ✅ Chat con clientes
- ✅ Perfil profesional
- ✅ Seguimiento de ganancias

## 🛠️ Stack Tecnológico

- **Frontend**: Flutter 3.9.2+
- **Backend**: Supabase (PostgreSQL, Auth, Storage, Realtime)
- **State Management**: Provider
- **Routing**: Named Routes
- **UI**: Material Design 3

## 📋 Requisitos Previos

- Flutter SDK 3.9.2 o superior
- Dart 3.0.0 o superior
- Android Studio / VS Code
- Cuenta de Supabase (https://supabase.com)

## 🔧 Instalación

1. **Clonar el repositorio**
```bash
git clone <url-del-repositorio>
cd rentalfriends
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar Supabase**

Edita el archivo `lib/config/app_constants.dart` y reemplaza con tus credenciales:

```dart
static const String supabaseUrl = 'TU_SUPABASE_URL';
static const String supabaseAnonKey = 'TU_SUPABASE_ANON_KEY';
```

4. **Crear la base de datos en Supabase**

Ejecuta el siguiente SQL en el SQL Editor de Supabase:

```sql
-- Tabla de usuarios
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  email TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('client', 'host')),
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE
);

-- Tabla de hosts
CREATE TABLE hosts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  age INTEGER NOT NULL,
  city TEXT NOT NULL,
  description TEXT NOT NULL,
  price_per_hour DECIMAL(10,2) NOT NULL,
  services TEXT[] NOT NULL,
  avatar_url TEXT NOT NULL,
  photos TEXT[],
  rating DECIMAL(3,2) DEFAULT 0.0,
  review_count INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE
);

-- Tabla de reservas
CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID REFERENCES users(id) ON DELETE CASCADE,
  host_id UUID REFERENCES hosts(id) ON DELETE CASCADE,
  booking_date TIMESTAMP WITH TIME ZONE NOT NULL,
  hours INTEGER NOT NULL,
  total_price DECIMAL(10,2) NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'rejected', 'completed', 'cancelled')),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE
);

-- Tabla de mensajes
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id UUID NOT NULL,
  sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de favoritos
CREATE TABLE favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  host_id UUID REFERENCES hosts(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, host_id)
);

-- Tabla de reseñas
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID REFERENCES bookings(id) ON DELETE CASCADE,
  client_id UUID REFERENCES users(id) ON DELETE CASCADE,
  host_id UUID REFERENCES hosts(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE hosts ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Políticas de seguridad (RLS)
-- Usuarios pueden leer su propia información
CREATE POLICY "Users can read own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Usuarios pueden actualizar su propia información
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);

-- Todos pueden leer hosts activos
CREATE POLICY "Anyone can read active hosts" ON hosts
  FOR SELECT USING (is_active = true);

-- Hosts pueden actualizar su propia información
CREATE POLICY "Hosts can update own data" ON hosts
  FOR UPDATE USING (auth.uid() = user_id);
```

5. **Crear los buckets de Storage en Supabase**

En Supabase Dashboard > Storage, crea dos buckets:
- `profile-images` (público)
- `host-images` (público)

6. **Ejecutar la aplicación**

```bash
flutter run
```

## 📱 Flujo de la Aplicación

### 1. Onboarding (Primera vez)
- 3 pantallas explicativas
- Presentación de la app

### 2. Selección de Registro
- **Cliente**: Formulario básico (nombre, email, contraseña)
- **Host**: Formulario completo (+ edad, ciudad, descripción, precio, servicios, foto)

### 3. Inicio de Sesión
- Email y contraseña
- Recuperación de contraseña
- Redirección automática según rol

### 4. Navegación Cliente
- **Home**: Listado de hosts
- **Favoritos**: Hosts guardados
- **Reservas**: Mis reservas
- **Chat**: Conversaciones
- **Perfil**: Configuración

### 5. Navegación Host
- **Dashboard**: Estadísticas y resumen
- **Calendario**: Disponibilidad
- **Solicitudes**: Pendientes/Aceptadas/Rechazadas
- **Chat**: Conversaciones con clientes
- **Perfil**: Mi perfil de host

## 🎨 Estructura del Proyecto

```
lib/
├── config/              # Configuraciones (colores, temas, rutas, constantes)
├── core/                # Configuración de Supabase
├── data/
│   ├── models/          # Modelos de datos
│   ├── repositories/    # Repositorios
│   └── services/        # Servicios (auth, storage)
├── presentation/
│   ├── providers/       # State management
│   ├── screens/         # Pantallas
│   │   ├── onboarding/
│   │   ├── auth/
│   │   ├── client/
│   │   └── host/
│   └── widgets/         # Widgets reutilizables
└── utils/               # Utilidades (validadores, formateadores)
```

## 🔐 Seguridad

- Row Level Security (RLS) habilitado en todas las tablas
- Autenticación con Supabase Auth
- Validación de datos en cliente y servidor
- Imágenes almacenadas en buckets seguros

## 📝 TODO - Próximas Funcionalidades

- [ ] Sistema de pagos integrado
- [ ] Chat en tiempo real con Supabase Realtime
- [ ] Sistema de reseñas y calificaciones
- [ ] Notificaciones push
- [ ] Filtros avanzados de búsqueda
- [ ] Panel administrativo web
- [ ] Sistema de verificación de identidad
- [ ] Geolocalización
- [ ] Modo oscuro

## 🐛 Problemas Conocidos

Ninguno por el momento. Si encuentras algún bug, por favor crea un issue.

## 📄 Licencia

Este proyecto es privado y no tiene licencia pública.

## 👥 Contacto

Para más información, contacta al equipo de desarrollo.

---

**Nota**: Recuerda configurar correctamente tus credenciales de Supabase antes de ejecutar la aplicación.
