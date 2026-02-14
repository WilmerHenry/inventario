# 🚀 Tech Inventory HUD - Sistema de Gestión de Inventario

![Flutter](https://img.shields.io/badge/Flutter-3.10.4-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0-0175C2?logo=dart)
![Supabase](https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase)
![BLoC](https://img.shields.io/badge/State-BLoC-00D9FF)

Aplicación de gestión de inventario técnico con estética HUD (Heads-Up Display) futurista, construida con Flutter, BLoC y Supabase siguiendo principios de Clean Architecture.

---

## ✨ Características Principales

### 🎯 Funcionalidades Core

- ✅ **Gestión de Productos**: Lista completa de inventario con información detallada
- ✅ **Movimientos de Stock**: Registro de entradas y salidas con validación
- ✅ **Búsqueda en Tiempo Real**: Filtrado instantáneo por nombre o SKU
- ✅ **Historial de Actividad**: Auditoría completa de todos los movimientos
- ✅ **Validación de Stock**: Prevención automática de stock negativo
- ✅ **Feedback Visual**: Notificaciones y animaciones HUD

### 🎨 Diseño HUD Futurista

- 🌟 Estética neón con colores cyan (#00F2FF) y rojo
- 🌟 Fuente Orbitron para apariencia tecnológica
- 🌟 Animaciones suaves y transiciones fluidas
- 🌟 Indicadores visuales de estado (stock bajo, operaciones exitosas)
- 🌟 Interfaz oscura optimizada para uso prolongado

### 🏗️ Arquitectura

- 📐 **Clean Architecture**: Separación en capas (Domain, Data, Presentation)
- 📐 **BLoC Pattern**: Gestión de estado reactiva y predecible
- 📐 **Repository Pattern**: Abstracción de fuentes de datos
- 📐 **Dependency Injection**: Desacoplamiento de componentes

---

## 📋 Requisitos Previos

- Flutter SDK 3.10.4 o superior
- Dart 3.0 o superior
- Cuenta en [Supabase](https://supabase.com)
- Editor de código (VS Code, Android Studio, etc.)

---

## 🚀 Instalación

### 1. Clonar el Repositorio

```bash
git clone <tu-repositorio>
cd inventario
```

### 2. Instalar Dependencias

```bash
flutter pub get
```

### 3. Configurar Supabase

#### a) Crear Proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com)
2. Crea un nuevo proyecto
3. Espera a que se complete la configuración

#### b) Ejecutar Script SQL

1. En Supabase, ve a **SQL Editor**
2. Copia y pega el contenido de `supabase_setup.sql`
3. Ejecuta el script completo
4. Verifica que las tablas se crearon correctamente

#### c) Obtener Credenciales

1. Ve a **Settings** → **API**
2. Copia:
   - **Project URL**
   - **anon/public key**

#### d) Configurar en la App

Edita `lib/main.dart` (líneas 18-19):

```dart
await Supabase.initialize(
  url: 'https://tu-proyecto.supabase.co',  // ← Pega tu URL aquí
  anonKey: 'tu-anon-key-aquí',             // ← Pega tu key aquí
);
```

### 4. Ejecutar la Aplicación

```bash
flutter run
```

---

## 📱 Guía de Uso

### 🏠 Pantalla Principal (Inventory)

**Funciones disponibles**:

- **Buscar**: Escribe en la barra superior para filtrar productos
- **Ver Detalles**: Toca cualquier tarjeta de producto
- **Ver Historial**: Toca el ícono de reloj (🕐) en el AppBar

**Indicadores visuales**:

- 🟦 **Borde Cyan**: Stock normal (≥5 unidades)
- 🟥 **Borde Rojo**: Stock bajo (<5 unidades)

### 📦 Pantalla de Detalles

**Información mostrada**:

- ID del producto
- SKU
- Stock actual con indicador visual
- Descripción (si existe)

**Acciones disponibles**:

- **REMOVE (OUT)**: Registrar salida de stock
- **ADD (IN)**: Registrar entrada de stock

### ➕➖ Diálogo de Movimiento

**Campos**:

1. **Cantidad** (obligatorio):
   - Solo números enteros positivos
   - Validación automática de stock disponible para salidas
2. **Razón** (opcional):
   - Motivo del movimiento (ej: "Venta", "Reposición", "Ajuste")

**Validaciones**:

- ❌ No permite cantidades vacías o cero
- ❌ No permite stock negativo en salidas
- ✅ Muestra stock actual para referencia

### 📊 Historial de Actividad

**Información por registro**:

- Nombre del producto
- Tipo de movimiento (ENTRADA/SALIDA)
- Cantidad movida
- Fecha y hora exacta
- Razón del movimiento (si se proporcionó)

**Funciones**:

- **Actualizar**: Toca el ícono de actualizar (🔄) para recargar
- **Ordenamiento**: Más recientes primero

---

## 🗂️ Estructura del Proyecto

```
lib/
├── main.dart                                    # Punto de entrada
├── features/
│   └── inventory/
│       ├── data/
│       │   ├── models/
│       │   │   ├── product_model.dart           # Modelo de producto
│       │   │   └── inventory_log_model.dart     # Modelo de log
│       │   └── repositories/
│       │       └── supabase_inventory_repository.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── product.dart                 # Entidad producto
│       │   │   └── inventory_log.dart           # Entidad log
│       │   └── repositories/
│       │       └── i_inventory_repository.dart  # Interfaz
│       └── presentation/
│           ├── bloc/
│           │   ├── inventory_bloc.dart          # Lógica de negocio
│           │   ├── inventory_event.dart         # Eventos
│           │   └── inventory_state.dart         # Estados
│           ├── pages/
│           │   ├── inventory_page.dart          # Página principal
│           │   ├── product_detail_page.dart     # Detalles
│           │   └── inventory_logs_page.dart     # Historial
│           └── widgets/
│               ├── product_card.dart            # Tarjeta de producto
│               └── movement_dialog.dart         # Diálogo de movimiento
```

---

## 🗄️ Esquema de Base de Datos

### Tabla: `products`

| Campo          | Tipo      | Descripción                |
| -------------- | --------- | -------------------------- |
| id             | UUID      | Identificador único        |
| name           | TEXT      | Nombre del producto        |
| description    | TEXT      | Descripción (opcional)     |
| sku            | TEXT      | Código SKU (opcional)      |
| stock_quantity | INTEGER   | Cantidad en stock          |
| image_url      | TEXT      | URL de imagen (opcional)   |
| category_id    | UUID      | ID de categoría (opcional) |
| created_at     | TIMESTAMP | Fecha de creación          |
| updated_at     | TIMESTAMP | Última actualización       |

### Tabla: `inventory_logs`

| Campo      | Tipo      | Descripción           |
| ---------- | --------- | --------------------- |
| id         | UUID      | Identificador único   |
| product_id | UUID      | Referencia a producto |
| type       | TEXT      | 'IN' o 'OUT'          |
| quantity   | INTEGER   | Cantidad movida       |
| reason     | TEXT      | Motivo (opcional)     |
| created_at | TIMESTAMP | Fecha del movimiento  |

### Trigger: `update_product_stock`

Actualiza automáticamente el `stock_quantity` cuando se inserta un registro en `inventory_logs`.

---

## 🎨 Paleta de Colores

| Color          | Hex       | Uso                          |
| -------------- | --------- | ---------------------------- |
| Cyan Neón      | `#00F2FF` | Primario, bordes, acentos    |
| Rojo Acento    | `#FF4444` | Alertas, stock bajo, salidas |
| Negro Profundo | `#020408` | Fondo principal              |
| Gris Oscuro    | `#0D1117` | Tarjetas, contenedores       |
| Blanco         | `#FFFFFF` | Texto principal              |

---

## 📦 Dependencias

```yaml
dependencies:
  flutter_bloc: ^8.1.6 # Gestión de estado
  supabase_flutter: ^2.6.0 # Backend
  google_fonts: ^6.2.1 # Fuente Orbitron
  equatable: ^2.0.5 # Comparación de objetos
  intl: ^0.19.0 # Formateo de fechas
  cached_network_image: ^3.3.1 # Caché de imágenes
```

---

## 🧪 Testing

### Ejecutar Tests

```bash
flutter test
```

### Análisis Estático

```bash
flutter analyze
```

---

## 🐛 Solución de Problemas

### Error: "The name 'InventoryPage' isn't a class"

**Solución**: Verifica que `inventory_page.dart` contenga la clase correcta y no código de otro widget.

### Error de conexión a Supabase

**Solución**:

1. Verifica que las credenciales en `main.dart` sean correctas
2. Asegúrate de tener conexión a internet
3. Verifica que el proyecto de Supabase esté activo

### Stock negativo después de salida

**Solución**: El trigger debe estar correctamente configurado. Re-ejecuta `supabase_setup.sql`.

### Logs no se muestran

**Solución**:

1. Verifica que existan registros en `inventory_logs`
2. Asegúrate de que el JOIN con `products` funcione
3. Revisa las políticas de RLS en Supabase

---

## 📝 Notas de Desarrollo

### Agregar Nuevo Producto (Manualmente en Supabase)

```sql
INSERT INTO products (name, sku, stock_quantity, description)
VALUES ('Producto Nuevo', 'SKU-001', 10, 'Descripción del producto');
```

### Consultar Logs de un Producto

```sql
SELECT * FROM inventory_logs
WHERE product_id = 'uuid-del-producto'
ORDER BY created_at DESC;
```

### Ver Productos con Stock Bajo

```sql
SELECT * FROM low_stock_products;
```

---

## 🤝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

---

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

---

## 👨‍💻 Autor

Desarrollado con ❤️ usando Flutter, BLoC y Supabase

---

## 📚 Recursos Adicionales

- [Documentación de Flutter](https://flutter.dev/docs)
- [BLoC Library](https://bloclibrary.dev)
- [Supabase Docs](https://supabase.com/docs)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

---

## 🎯 Roadmap Futuro

- [ ] Autenticación de usuarios
- [ ] Categorías de productos
- [ ] Exportación de reportes (PDF/Excel)
- [ ] Gráficos de estadísticas
- [ ] Notificaciones push para stock bajo
- [ ] Modo offline con sincronización
- [ ] Escaneo de códigos de barras
- [ ] Multi-idioma (i18n)

---

**¿Preguntas o problemas?** Abre un issue en el repositorio.

**¡Disfruta gestionando tu inventario con estilo HUD! 🚀**
