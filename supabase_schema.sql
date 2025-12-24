-- ============================================
-- RENTALFRIENDS - SCHEMA DE BASE DE DATOS
-- Supabase PostgreSQL
-- ============================================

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

-- Tabla de chats
CREATE TABLE chats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id UUID REFERENCES users(id) ON DELETE CASCADE,
  host_id UUID REFERENCES hosts(id) ON DELETE CASCADE,
  booking_id UUID REFERENCES bookings(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(client_id, host_id)
);

-- Tabla de mensajes
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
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

-- Crear índices para mejorar el rendimiento
CREATE INDEX idx_hosts_city ON hosts(city);
CREATE INDEX idx_hosts_rating ON hosts(rating DESC);
CREATE INDEX idx_hosts_price ON hosts(price_per_hour);
CREATE INDEX idx_bookings_client ON bookings(client_id);
CREATE INDEX idx_bookings_host ON bookings(host_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_date ON bookings(booking_date);
CREATE INDEX idx_messages_chat ON messages(chat_id);
CREATE INDEX idx_messages_created ON messages(created_at DESC);

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Habilitar RLS en todas las tablas
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE hosts ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- ============================================
-- POLÍTICAS DE SEGURIDAD - USERS
-- ============================================

-- Usuarios pueden leer su propia información
CREATE POLICY "Users can read own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Usuarios pueden actualizar su propia información
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);

-- Permitir inserción durante el registro
CREATE POLICY "Users can insert on signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- ============================================
-- POLÍTICAS DE SEGURIDAD - HOSTS
-- ============================================

-- Todos pueden leer hosts activos
CREATE POLICY "Anyone can read active hosts" ON hosts
  FOR SELECT USING (is_active = true);

-- Hosts pueden leer su propia información aunque esté inactivo
CREATE POLICY "Hosts can read own data" ON hosts
  FOR SELECT USING (auth.uid() = user_id);

-- Hosts pueden crear su perfil (permite registro inicial)
CREATE POLICY "Enable insert for authenticated users during registration" ON hosts
  FOR INSERT 
  WITH CHECK (
    auth.uid() = user_id 
    OR 
    EXISTS (
      SELECT 1 FROM users 
      WHERE users.id = user_id 
      AND users.role = 'host'
    )
  );

-- Hosts pueden actualizar su propia información
CREATE POLICY "Hosts can update own data" ON hosts
  FOR UPDATE USING (auth.uid() = user_id);

-- ============================================
-- POLÍTICAS DE SEGURIDAD - BOOKINGS
-- ============================================

-- Clientes pueden leer sus propias reservas
CREATE POLICY "Clients can read own bookings" ON bookings
  FOR SELECT USING (auth.uid() = client_id);

-- Hosts pueden leer las reservas hechas a ellos
CREATE POLICY "Hosts can read bookings for them" ON bookings
  FOR SELECT USING (
    auth.uid() IN (
      SELECT user_id FROM hosts WHERE id = bookings.host_id
    )
  );

-- Clientes pueden crear reservas
CREATE POLICY "Clients can create bookings" ON bookings
  FOR INSERT WITH CHECK (auth.uid() = client_id);

-- Clientes pueden actualizar sus reservas (cancelar)
CREATE POLICY "Clients can update own bookings" ON bookings
  FOR UPDATE USING (auth.uid() = client_id);

-- Hosts pueden actualizar reservas hechas a ellos (aceptar/rechazar)
CREATE POLICY "Hosts can update bookings for them" ON bookings
  FOR UPDATE USING (
    auth.uid() IN (
      SELECT user_id FROM hosts WHERE id = bookings.host_id
    )
  );

-- ============================================
-- POLÍTICAS DE SEGURIDAD - CHATS
-- ============================================

-- Usuarios pueden leer chats en los que participan
CREATE POLICY "Users can read own chats" ON chats
  FOR SELECT USING (
    auth.uid() = client_id OR 
    auth.uid() IN (SELECT user_id FROM hosts WHERE id = chats.host_id)
  );

-- Usuarios pueden crear chats
CREATE POLICY "Users can create chats" ON chats
  FOR INSERT WITH CHECK (
    auth.uid() = client_id OR 
    auth.uid() IN (SELECT user_id FROM hosts WHERE id = chats.host_id)
  );

-- ============================================
-- POLÍTICAS DE SEGURIDAD - MESSAGES
-- ============================================

-- Usuarios pueden leer mensajes de sus chats
CREATE POLICY "Users can read messages from own chats" ON messages
  FOR SELECT USING (
    chat_id IN (
      SELECT id FROM chats 
      WHERE client_id = auth.uid() OR 
            host_id IN (SELECT id FROM hosts WHERE user_id = auth.uid())
    )
  );

-- Usuarios pueden enviar mensajes a sus chats
CREATE POLICY "Users can send messages to own chats" ON messages
  FOR INSERT WITH CHECK (
    sender_id = auth.uid() AND
    chat_id IN (
      SELECT id FROM chats 
      WHERE client_id = auth.uid() OR 
            host_id IN (SELECT id FROM hosts WHERE user_id = auth.uid())
    )
  );

-- Usuarios pueden actualizar mensajes (marcar como leído)
CREATE POLICY "Users can update messages in own chats" ON messages
  FOR UPDATE USING (
    chat_id IN (
      SELECT id FROM chats 
      WHERE client_id = auth.uid() OR 
            host_id IN (SELECT id FROM hosts WHERE user_id = auth.uid())
    )
  );

-- ============================================
-- POLÍTICAS DE SEGURIDAD - FAVORITES
-- ============================================

-- Usuarios pueden leer sus propios favoritos
CREATE POLICY "Users can read own favorites" ON favorites
  FOR SELECT USING (auth.uid() = user_id);

-- Usuarios pueden agregar favoritos
CREATE POLICY "Users can insert favorites" ON favorites
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Usuarios pueden eliminar sus favoritos
CREATE POLICY "Users can delete own favorites" ON favorites
  FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- POLÍTICAS DE SEGURIDAD - REVIEWS
-- ============================================

-- Todos pueden leer reseñas
CREATE POLICY "Anyone can read reviews" ON reviews
  FOR SELECT USING (true);

-- Clientes pueden crear reseñas de sus reservas completadas
CREATE POLICY "Clients can create reviews" ON reviews
  FOR INSERT WITH CHECK (auth.uid() = client_id);

-- ============================================
-- FUNCIONES Y TRIGGERS
-- ============================================

-- Función para actualizar el rating de un host
CREATE OR REPLACE FUNCTION update_host_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE hosts
  SET 
    rating = (SELECT AVG(rating) FROM reviews WHERE host_id = NEW.host_id),
    review_count = (SELECT COUNT(*) FROM reviews WHERE host_id = NEW.host_id)
  WHERE id = NEW.host_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para actualizar rating al insertar reseña
CREATE TRIGGER trigger_update_host_rating
AFTER INSERT ON reviews
FOR EACH ROW
EXECUTE FUNCTION update_host_rating();

-- Función para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para actualizar updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_hosts_updated_at BEFORE UPDATE ON hosts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- STORAGE BUCKETS
-- ============================================
-- Estos buckets deben crearse desde el dashboard de Supabase:
-- 1. profile-images (público)
-- 2. host-images (público)

-- ============================================
-- DATOS DE PRUEBA (OPCIONAL)
-- ============================================

-- Nota: Los datos de prueba deben insertarse después de crear usuarios
-- a través de la autenticación de Supabase

