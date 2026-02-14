# 🛡️ GUÍA DE VERIFICACIÓN SUPABASE (RLS & TABLAS)

Esta guía te ayuda a verificar si tu configuración actual de Supabase es compatible con las nuevas funcionalidades de la App (especialmente "Crear Producto").

## 1. TABLA `products`

La app espera que tu tabla tenga (al menos) estos campos:

| Campo            | Tipo | Requerido | Nota                |
| ---------------- | ---- | --------- | ------------------- |
| `id`             | uuid | Sí        | Primary Key         |
| `name`           | text | Sí        | Nombre del producto |
| `description`    | text | No        | Opcional            |
| `sku`            | text | No        | Opcional            |
| `stock_quantity` | int4 | Sí        | Default: 0          |
| `image_url`      | text | No        | Opcional            |
| `category_id`    | uuid | No        | Opcional            |

---

## 2. POLÍTICAS RLS (Row Level Security)

Para que la app funcione correctamente, necesitas las siguientes políticas.
Vé a **Authentication > Policies** en tu dashboard de Supabase.

### ✅ Lectura (SELECT)

Necesaria para que la app muestre la lista de productos.

```sql
-- Opción 1: Todo público (si usas anon key)
CREATE POLICY "Enable read access for all users"
ON "public"."products" FOR SELECT
USING (true);

-- Opción 2: Solo autenticados (si los usuarios hacen login)
CREATE POLICY "Enable read access for authenticated users only"
ON "public"."products" FOR SELECT
TO authenticated
USING (true);
```

### ✅ Creación (INSERT)

**CRÍTICO:** Necesaria para que funcione el botón de "Agregar Producto".

```sql
-- Opción A: Permitir crear a cualquiera (menos seguro, bueno para test)
CREATE POLICY "Enable insert for anon users"
ON "public"."products" FOR INSERT
WITH CHECK (true);

-- Opción B: Solo usuarios autenticados (Recomendado)
CREATE POLICY "Enable insert for authenticated users only"
ON "public"."products" FOR INSERT
TO authenticated
WITH CHECK (true);
```

### ✅ Actualización (UPDATE)

Necesaria para cuando registras movimientos (IN/OUT) y el stock cambia automáticamente.

```sql
-- Permitir actualizar productos
CREATE POLICY "Enable update for users"
ON "public"."products" FOR UPDATE
USING (true)
WITH CHECK (true);
```

---

## 3. TABLA `inventory_logs` (Opcional pero Recomendada)

Si quieres usar el historial de movimientos, necesitas esta tabla:

| Campo        | Tipo      | Nota              |
| ------------ | --------- | ----------------- |
| `id`         | uuid      | PK                |
| `product_id` | uuid      | FK -> products.id |
| `type`       | text      | 'IN' o 'OUT'      |
| `quantity`   | int4      | > 0               |
| `reason`     | text      | Opcional          |
| `created_at` | timestamp | Default: now()    |

**Nota Importante sobre RLS para Logs:**
Asegúrate de tener políticas de `Insert` (para guardar el log) y `Select` (para ver el historial) en esta tabla también.

---

## 🔍 SÍNTOMAS COMUNES DE ERROR RLS

Si ves errores como:

- "Permission denied"
- "new row violates row-level security policy"
- La lista de productos sale vacía aunque hay datos

👉 **Solución:** Revisa tus Políticas RLS en Supabase y asegúrate de que el rol `anon` (si no haces login) o `authenticated` tenga permiso para las acciones que intentas realizar.
