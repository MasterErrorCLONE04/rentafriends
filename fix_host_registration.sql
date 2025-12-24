-- ============================================
-- FIX: Permitir registro de hosts
-- ============================================

-- Primero eliminamos la política antigua restrictiva
DROP POLICY IF EXISTS "Hosts can insert own data" ON hosts;

-- Creamos una nueva política más permisiva para el registro
-- Esta política permite insertar si:
-- 1. El user_id corresponde al usuario autenticado (auth.uid())
-- 2. O si existe un usuario recién creado con ese ID en la tabla users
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

-- Alternativa más simple (si la anterior no funciona):
-- Esta permite que cualquier usuario con role='host' en la tabla users pueda crear su perfil
-- DROP POLICY IF EXISTS "Enable insert for authenticated users during registration" ON hosts;
-- CREATE POLICY "Enable host profile creation" ON hosts
--   FOR INSERT 
--   WITH CHECK (
--     user_id IN (
--       SELECT id FROM users WHERE role = 'host'
--     )
--   );

