-- ============================================
-- SCRIPT DE CONFIGURACIÓN COMPLETA - SUPABASE
-- Aplicación: Tech Inventory HUD
-- ============================================

-- ============================================
-- 1. TABLA DE PRODUCTOS
-- ============================================

CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  sku TEXT,
  stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
  image_url TEXT,
  category_id UUID,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para optimización
CREATE INDEX IF NOT EXISTS idx_products_name ON products(name);
CREATE INDEX IF NOT EXISTS idx_products_sku ON products(sku);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);

-- ============================================
-- 2. TABLA DE LOGS DE INVENTARIO
-- ============================================

CREATE TABLE IF NOT EXISTS inventory_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('IN', 'OUT')),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  reason TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para optimización de consultas
CREATE INDEX IF NOT EXISTS idx_inventory_logs_created_at ON inventory_logs(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_inventory_logs_product_id ON inventory_logs(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_logs_type ON inventory_logs(type);

-- ============================================
-- 3. FUNCIÓN PARA ACTUALIZAR STOCK AUTOMÁTICAMENTE
-- ============================================

CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
  -- Si es una entrada (IN), sumar al stock
  IF NEW.type = 'IN' THEN
    UPDATE products 
    SET stock_quantity = stock_quantity + NEW.quantity,
        updated_at = NOW()
    WHERE id = NEW.product_id;
    
  -- Si es una salida (OUT), restar del stock
  ELSIF NEW.type = 'OUT' THEN
    UPDATE products 
    SET stock_quantity = stock_quantity - NEW.quantity,
        updated_at = NOW()
    WHERE id = NEW.product_id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 4. TRIGGER PARA EJECUTAR LA FUNCIÓN
-- ============================================

DROP TRIGGER IF EXISTS trigger_update_stock ON inventory_logs;

CREATE TRIGGER trigger_update_stock
AFTER INSERT ON inventory_logs
FOR EACH ROW
EXECUTE FUNCTION update_product_stock();

-- ============================================
-- 5. FUNCIÓN PARA ACTUALIZAR TIMESTAMP
-- ============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- 6. TRIGGER PARA ACTUALIZAR TIMESTAMP EN PRODUCTOS
-- ============================================

DROP TRIGGER IF EXISTS trigger_update_products_timestamp ON products;

CREATE TRIGGER trigger_update_products_timestamp
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 7. DATOS DE PRUEBA (OPCIONAL)
-- ============================================

-- Insertar productos de ejemplo
INSERT INTO products (name, sku, stock_quantity, description) VALUES
('Laptop HP Pavilion 15', 'LAP-HP-001', 25, 'Laptop empresarial Intel Core i5, 8GB RAM, 256GB SSD'),
('Mouse Logitech MX Master 3', 'MOU-LOG-001', 50, 'Mouse inalámbrico ergonómico con precisión avanzada'),
('Teclado Mecánico Corsair K70', 'TEC-COR-001', 15, 'Teclado mecánico RGB con switches Cherry MX'),
('Monitor Dell UltraSharp 27"', 'MON-DEL-001', 10, 'Monitor 4K IPS con calibración de color profesional'),
('Webcam Logitech C920', 'WEB-LOG-001', 30, 'Webcam Full HD 1080p con micrófono estéreo'),
('Auriculares Sony WH-1000XM4', 'AUR-SON-001', 20, 'Auriculares con cancelación de ruido activa'),
('Disco Duro Externo 2TB', 'HDD-SEA-001', 40, 'Disco duro portátil USB 3.0'),
('Hub USB-C 7 en 1', 'HUB-ANK-001', 35, 'Hub multipuerto con HDMI, USB-A, lector SD'),
('Cable HDMI 2.1 Premium', 'CAB-HDM-001', 100, 'Cable HDMI 4K@120Hz, 2 metros'),
('Soporte para Laptop', 'SOP-LAP-001', 18, 'Soporte ergonómico ajustable de aluminio')
ON CONFLICT DO NOTHING;

-- Insertar algunos logs de ejemplo
INSERT INTO inventory_logs (product_id, type, quantity, reason)
SELECT 
  id,
  'IN',
  10,
  'Reposición inicial de inventario'
FROM products
WHERE sku = 'LAP-HP-001'
LIMIT 1;

INSERT INTO inventory_logs (product_id, type, quantity, reason)
SELECT 
  id,
  'OUT',
  5,
  'Venta a cliente corporativo'
FROM products
WHERE sku = 'MOU-LOG-001'
LIMIT 1;

INSERT INTO inventory_logs (product_id, type, quantity, reason)
SELECT 
  id,
  'IN',
  20,
  'Compra a proveedor'
FROM products
WHERE sku = 'CAB-HDM-001'
LIMIT 1;

-- ============================================
-- 8. POLÍTICAS DE SEGURIDAD (ROW LEVEL SECURITY)
-- ============================================

-- Habilitar RLS en las tablas
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_logs ENABLE ROW LEVEL SECURITY;

-- Política para permitir lectura pública de productos
CREATE POLICY "Permitir lectura pública de productos"
ON products FOR SELECT
USING (true);

-- Política para permitir inserción autenticada de productos
CREATE POLICY "Permitir inserción autenticada de productos"
ON products FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Política para permitir actualización autenticada de productos
CREATE POLICY "Permitir actualización autenticada de productos"
ON products FOR UPDATE
USING (auth.role() = 'authenticated');

-- Política para permitir lectura pública de logs
CREATE POLICY "Permitir lectura pública de logs"
ON inventory_logs FOR SELECT
USING (true);

-- Política para permitir inserción autenticada de logs
CREATE POLICY "Permitir inserción autenticada de logs"
ON inventory_logs FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- ============================================
-- 9. VISTAS ÚTILES (OPCIONAL)
-- ============================================

-- Vista para productos con stock bajo (menos de 10 unidades)
CREATE OR REPLACE VIEW low_stock_products AS
SELECT 
  id,
  name,
  sku,
  stock_quantity,
  description
FROM products
WHERE stock_quantity < 10
ORDER BY stock_quantity ASC;

-- Vista para resumen de movimientos por producto
CREATE OR REPLACE VIEW product_movement_summary AS
SELECT 
  p.id,
  p.name,
  p.sku,
  p.stock_quantity AS current_stock,
  COUNT(il.id) AS total_movements,
  SUM(CASE WHEN il.type = 'IN' THEN il.quantity ELSE 0 END) AS total_in,
  SUM(CASE WHEN il.type = 'OUT' THEN il.quantity ELSE 0 END) AS total_out
FROM products p
LEFT JOIN inventory_logs il ON p.id = il.product_id
GROUP BY p.id, p.name, p.sku, p.stock_quantity
ORDER BY p.name;

-- ============================================
-- 10. COMENTARIOS EN TABLAS Y COLUMNAS
-- ============================================

COMMENT ON TABLE products IS 'Tabla principal de productos del inventario';
COMMENT ON COLUMN products.id IS 'Identificador único del producto';
COMMENT ON COLUMN products.name IS 'Nombre del producto';
COMMENT ON COLUMN products.sku IS 'Código SKU del producto';
COMMENT ON COLUMN products.stock_quantity IS 'Cantidad actual en stock';

COMMENT ON TABLE inventory_logs IS 'Registro de todos los movimientos de inventario';
COMMENT ON COLUMN inventory_logs.type IS 'Tipo de movimiento: IN (entrada) o OUT (salida)';
COMMENT ON COLUMN inventory_logs.quantity IS 'Cantidad de unidades movidas';
COMMENT ON COLUMN inventory_logs.reason IS 'Razón o motivo del movimiento';

-- ============================================
-- FIN DEL SCRIPT
-- ============================================

-- Verificar que todo se creó correctamente
SELECT 'Tablas creadas:' AS status;
SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('products', 'inventory_logs');

SELECT 'Triggers creados:' AS status;
SELECT trigger_name FROM information_schema.triggers WHERE trigger_schema = 'public';

SELECT 'Productos insertados:' AS status;
SELECT COUNT(*) AS total_products FROM products;

SELECT 'Logs insertados:' AS status;
SELECT COUNT(*) AS total_logs FROM inventory_logs;
