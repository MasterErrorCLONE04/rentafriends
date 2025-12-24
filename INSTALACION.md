# 🚀 Guía de Instalación - RentalFriends MVP

Esta guía te llevará paso a paso desde cero hasta tener la aplicación funcionando en tu dispositivo.

---

## 📋 Requisitos Previos

### 1. Software Necesario
- ✅ [Flutter SDK](https://docs.flutter.dev/get-started/install) (versión 3.9.2 o superior)
- ✅ [Android Studio](https://developer.android.com/studio) o [VS Code](https://code.visualstudio.com/)
- ✅ Git
- ✅ Un dispositivo Android/iOS o emulador

### 2. Cuenta de Supabase
- ✅ Crear cuenta gratuita en [supabase.com](https://supabase.com)

---

## 🔧 Paso 1: Verificar Flutter

Abre una terminal y ejecuta:

```bash
flutter doctor
```

Deberías ver algo como:
```
[✓] Flutter (Channel stable, 3.9.2)
[✓] Android toolchain
[✓] VS Code or Android Studio
[✓] Connected device
```

Si hay problemas, sigue las instrucciones que te da Flutter.

---

## 📂 Paso 2: Clonar el Proyecto

```bash
# Si tienes el código en un repositorio
git clone <url-del-repositorio>

# O si tienes el proyecto localmente, navega a la carpeta
cd rentalfriends
```

---

## 📦 Paso 3: Instalar Dependencias

```bash
flutter pub get
```

Esto descargará todas las dependencias necesarias (puede tardar unos minutos).

---

## 🗄️ Paso 4: Configurar Supabase

### 4.1 Crear Proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com)
2. Clic en "Start your project"
3. Clic en "New project"
4. Completa:
   - **Name**: RentalFriends
   - **Database Password**: (guarda esta contraseña)
   - **Region**: Elige la más cercana
   - **Pricing Plan**: Free
5. Clic en "Create new project"
6. Espera 1-2 minutos mientras se crea

### 4.2 Obtener Credenciales

1. En el dashboard del proyecto, ve a **Settings** (⚙️) → **API**
2. Copia:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public**: `eyJhbGciOi...` (es una clave larga)

### 4.3 Configurar en la App

Abre el archivo `lib/config/app_constants.dart` y reemplaza:

```dart
// ANTES (líneas 9-10)
static const String supabaseUrl = 'TU_SUPABASE_URL';
static const String supabaseAnonKey = 'TU_SUPABASE_ANON_KEY';

// DESPUÉS (con tus valores reales)
static const String supabaseUrl = 'https://xxxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbGciOi...tu-clave-real...';
```

**⚠️ IMPORTANTE**: No compartas estas credenciales públicamente.

---

## 🗃️ Paso 5: Crear Base de Datos

### 5.1 Ejecutar Script SQL

1. En Supabase, ve a **SQL Editor** (icono de base de datos)
2. Clic en "New query"
3. Copia **TODO** el contenido del archivo `supabase_schema.sql`
4. Pégalo en el editor
5. Clic en "Run" (botón verde)
6. Deberías ver "Success. No rows returned"

Esto crea:
- ✅ 7 tablas (users, hosts, bookings, chats, messages, favorites, reviews)
- ✅ Índices para optimización
- ✅ Row Level Security (RLS)
- ✅ Políticas de seguridad
- ✅ Triggers automáticos

### 5.2 Crear Buckets de Storage

1. Ve a **Storage** (icono de carpeta)
2. Clic en "Create a new bucket"
3. Crear el primer bucket:
   - **Name**: `profile-images`
   - **Public bucket**: ✅ SÍ (activar)
   - Clic en "Create bucket"
4. Crear el segundo bucket:
   - **Name**: `host-images`
   - **Public bucket**: ✅ SÍ (activar)
   - Clic en "Create bucket"

### 5.3 Configurar Autenticación

1. Ve a **Authentication** → **Settings**
2. En "Site URL" poner: `http://localhost`
3. En "Email Auth":
   - Activar "Enable Email Signup"
   - Activar "Confirm Email" si quieres validación por email (opcional para desarrollo)
4. Guardar cambios

---

## 📱 Paso 6: Preparar Dispositivo

### Opción A: Usar Emulador

**Android:**
```bash
# Crear emulador desde Android Studio
# Tools → Device Manager → Create Device
```

**iOS (solo en Mac):**
```bash
open -a Simulator
```

### Opción B: Usar Dispositivo Real

**Android:**
1. Activar "Opciones de desarrollador" en el teléfono
2. Activar "Depuración USB"
3. Conectar con cable USB
4. Aceptar permiso en el teléfono

**iOS:**
1. Registrar dispositivo en Apple Developer
2. Conectar con cable
3. Confiar en la computadora

Verificar dispositivo:
```bash
flutter devices
```

---

## 🎯 Paso 7: Ejecutar la Aplicación

### 7.1 Primera Ejecución

```bash
flutter run
```

La primera vez puede tardar 5-10 minutos compilando. Flutter mostrará:
```
Launching lib/main.dart on [dispositivo] in debug mode...
✓ Built build/app/outputs/flutter-apk/app-debug.apk
```

### 7.2 Hot Reload (Durante Desarrollo)

Cuando la app esté corriendo:
- Presiona `r` para hot reload (recarga rápida)
- Presiona `R` para hot restart (recarga completa)
- Presiona `q` para salir

---

## 🎨 Paso 8: Probar la Aplicación

### 8.1 Primera Vez (Onboarding)

La app mostrará 3 pantallas de onboarding. Desliza o presiona "Siguiente".

### 8.2 Crear Cuenta de Cliente

1. Clic en "Crear cuenta"
2. Seleccionar "Quiero usar la app"
3. Completar formulario:
   - Nombre: Juan Pérez
   - Email: juan@test.com
   - Contraseña: test123
4. Clic en "Registrarme"
5. Volver a "Iniciar sesión"
6. Ingresar credenciales
7. ✅ Deberías ver el Home con 5 tabs en la parte inferior

### 8.3 Crear Cuenta de Host

1. Cerrar sesión desde el Perfil
2. En Login, clic en "Crear cuenta"
3. Seleccionar "Quiero ser Host"
4. Completar formulario:
   - Nombre: María García
   - Edad: 25
   - Email: maria@test.com
   - Contraseña: test123
   - Ciudad: Ciudad de México
   - Precio: 50
   - Descripción: "Soy una persona amigable..."
   - Servicios: Seleccionar al menos uno
   - **Foto**: ⚠️ OBLIGATORIA (clic en el círculo)
5. Clic en "Crear perfil como Host"
6. Volver a "Iniciar sesión"
7. Ingresar credenciales
8. ✅ Deberías ver el Dashboard del host

---

## ✅ Verificación

### Cliente debe ver:
- ✅ Home con mensaje de bienvenida
- ✅ 5 tabs: Home, Favoritos, Reservas, Chat, Perfil
- ✅ Navegación fluida entre tabs
- ✅ Opción de cerrar sesión en Perfil

### Host debe ver:
- ✅ Dashboard con estadísticas
- ✅ 5 tabs: Dashboard, Calendario, Solicitudes, Chat, Perfil
- ✅ Perfil completo con foto y descripción
- ✅ Precio por hora visible

---

## 🐛 Solución de Problemas

### Error: "No internet connection"
- Verificar que el emulador/dispositivo tenga internet
- Verificar credenciales de Supabase

### Error: "Failed to load hosts"
- Verificar que las tablas se crearon en Supabase
- Revisar políticas RLS

### Error: "Cannot upload image"
- Verificar que los buckets estén creados
- Verificar que sean públicos
- En Android: Verificar permisos en AndroidManifest.xml

### Error de compilación
```bash
flutter clean
flutter pub get
flutter run
```

### La app no muestra hosts
- Aún no hay hosts creados
- Crear un host desde el registro
- El host debe tener `is_active = true`

---

## 📱 Ejecutar en Producción

### Compilar APK (Android)
```bash
flutter build apk --release
```
El APK estará en: `build/app/outputs/flutter-apk/app-release.apk`

### Compilar para iOS
```bash
flutter build ios --release
```

---

## 🔐 Seguridad en Producción

Antes de publicar:

1. **Cambiar credenciales**
   - Crear proyecto de producción en Supabase
   - Usar variables de entorno
   - NUNCA subir credenciales al repositorio

2. **Configurar Storage**
   - Límites de tamaño
   - Tipos de archivo permitidos
   - Rate limiting

3. **Revisar RLS**
   - Probar todas las políticas
   - Verificar que no haya data leaks

4. **Email**
   - Configurar SMTP real
   - Templates profesionales
   - Activar confirmación por email

---

## 📞 Soporte

Si tienes problemas:

1. Revisar esta guía completa
2. Revisar `GUIA_DESARROLLO.md`
3. Revisar logs de Flutter: `flutter logs`
4. Revisar logs de Supabase en el dashboard

---

## 🎉 ¡Listo!

Tu aplicación RentalFriends está funcionando. Ahora puedes:

- ✅ Explorar las funcionalidades
- ✅ Crear más usuarios de prueba
- ✅ Modificar el código
- ✅ Agregar nuevas features
- ✅ Personalizar el diseño

**Recursos útiles:**
- `README.md` - Información general
- `GUIA_DESARROLLO.md` - Guía para desarrolladores
- `RESUMEN_MVP.md` - Resumen del proyecto
- `supabase_schema.sql` - Schema de la base de datos

---

**¡Feliz desarrollo! 🚀**

