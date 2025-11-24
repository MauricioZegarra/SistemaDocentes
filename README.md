# 📘 **Sistema de Gestión de Docentes – Flutter + SQLite**

Aplicación móvil desarrollada en **Flutter** para gestionar información académica relacionada a:

* 👨‍🏫 **Docentes**
* 🏷️ **Categorías de Docente**
* 📚 **Régimen de Docente**
* 🏫 **Departamentos Académicos**

Creado como parte del curso **Negocios Electrónicos – 2025**, implementando CRUD completo, manejo de estados lógicos, filtros, selección de tablas referenciales y una interfaz moderna inspirada en mockups desarrollados en Figma.

---

## ✨ **Características principales**

### 🔹 **1. Gestión completa (CRUD)**

Cada tabla implementa:

* ➕ **Adición**
* ✏️ **Modificación**
* 🗑️ **Eliminación lógica** (Estado = `*`)
* 🔄 **Inactivar / Reactivar**
* 🔍 **Búsqueda por código o nombre**
* 💾 **Guardar / Cancelar**

Los registros nuevos se crean siempre con:

```
estado = 'A'  (Activo)
```

### 🔹 **2. Estado de Registro**

Todas las tablas manejan un estado:

* `A` → Activo
* `I` → Inactivo
* `*` → Eliminado lógicamente

### 🔹 **3. Tablas referenciales**

El formulario de docentes referencia a:

* Categoría
* Régimen
* Departamento

Estas se seleccionan en pantallas separadas mostrando **solo registros activos**, ordenados alfabéticamente.

### 🔹 **4. Ordenamiento**

Las listas se presentan por **nombre (default)** utilizando:

```
ORDER BY nombre COLLATE NOCASE
```

### 🔹 **5. Persistencia local**

La base de datos se maneja con:

* **SQLite**
* **sqflite** como motor principal
* **seed_data** para cargar datos iniciales

### 🔹 **6. Diseño moderno y profesional**

* Paleta de colores personalizada
* Tarjetas con sombras
* Headers con gradientes
* Botones modernos
* Un estilo consistente para toda la app

---

## 🗂️ **Estructura del proyecto**

```
lib/
 ├── data/
 │    ├── categoria_dao.dart
 │    ├── docente_dao.dart
 │    ├── departamento_dao.dart
 │    ├── regimen_dao.dart
 │    └── seed_data.dart
 │
 ├── db/
 │    └── app_database.dart
 │
 ├── models/
 │    ├── categoria.dart
 │    ├── docente.dart
 │    ├── departamento.dart
 │    └── regimen.dart
 │
 ├── screens/
 │    ├── categorias/
 │    │     ├── categorias_list_screen.dart
 │    │     └── categoria_form_screen.dart
 │    │
 │    ├── regimen/
 │    │     ├── regimen_list_screen.dart
 │    │     └── regimen_form_screen.dart
 │    │
 │    ├── departamentos/
 │    │     ├── departamentos_list_screen.dart
 │    │     └── departamento_form_screen.dart
 │    │
 │    ├── docentes/
 │    │     ├── docentes_list_screen.dart
 │    │     └── docente_form_screen.dart
 │    │
 │    ├── seleccion/
 │    │     ├── seleccionar_categoria_screen.dart
 │    │     ├── seleccionar_regimen_screen.dart
 │    │     └── seleccionar_departamento_screen.dart
 │
 │── main.dart
```

---

## 🛠️ **Tecnologías utilizadas**

| Tecnología           | Uso                   |
| -------------------- | --------------------- |
| **Flutter**          | UI + lógica de la app |
| **Dart**             | Lenguaje principal    |
| **SQLite (sqflite)** | Base de datos local   |
| **Path Provider**    | Localización de BD    |
| **Material 3**       | Estilos visuales      |

---

## 🚀 **Cómo ejecutar el proyecto**

### 1️⃣ Clona el repositorio

```
git clone https://github.com/MauricioZegarra/SistemaDocentes.git
cd SistemaDocentes
```

### 2️⃣ Instala dependencias

```
flutter pub get
```

### 3️⃣ Ejecuta el proyecto

```
flutter run
```

### 4️⃣ Si quieres resetear la BD

Borrar el archivo:

```
/data/data/<app_id>/databases/negocios.db
```

(O en Windows → borrar desde el emulador)

---

## 📄 **Licencia**

Proyecto académico, uso libre para fines educativos.

---
>>>>>>> origin/ower
