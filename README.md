#  Mis Gastos - Control Financiero Personal

Una aplicación móvil moderna y elegante construida con **Flutter** para llevar un registro detallado de tus ingresos y gastos diarios de forma rápida, segura y local.

---

## Características Principales

*   **Registro de Transacciones:** Agrega tus ingresos y egresos especificando monto, fecha, categoría y una descripción.
*   **Dashboard Visual:** Resumen dinámico del balance general, total de ingresos y total de gastos actuales con un diseño adaptativo y libre de desbordamientos.
*   **Informes y Estadísticas Avanzadas:**
    *   **Gráficos Interactivos:** Visualiza la distribución de tus gastos por categoría mediante gráficos circulares dinámicos (`fl_chart`).
    *   **Filtros de Período:** Consulta tus datos filtrando por día, semana, mes o año.
    *   **Filtros de Categoría y Tipo:** Filtra de forma precisa por categorías específicas y tipos de transacción (Ingresos, Gastos o Ambos).
*   **Gestión de Categorías:** Categorías predefinidas (Alimentación, Transporte, Compras, Ocio, Salud, Hogar, etc.) con colores e íconos distintivos.
*   **Almacenamiento Local:** Todos tus datos se guardan de forma 100% segura y privada en tu dispositivo usando SQLite.

---

## Stack tecnológico

*   **Framework:** [Flutter](https://flutter.dev) (Dart)
*   **Gestión de Estado:** [Flutter BLoC / Cubits](https://pub.dev/packages/flutter_bloc) para una lógica de negocio limpia y reactiva.
*   **Base de Datos:** [sqflite](https://pub.dev/packages/sqflite) (SQLite local) junto con [path](https://pub.dev/packages/path) para persistencia relacional.
*   **Gráficos:** [fl_chart](https://pub.dev/packages/fl_chart) para diagramas dinámicos.
*   **Tipografía y Estilos:** [google_fonts](https://pub.dev/packages/google_fonts) con diseño basado en **Material 3**.
*   **Formato y Fechas:** [intl](https://pub.dev/packages/intl) para localización y formateo de moneda/fechas.

---

##  Estructura del proyecto

El proyecto sigue una arquitectura por capas bien definida y modular:

```text
lib/
├── core/            # Configuración del tema, colores globales y constantes.
├── data/
│   ├── database/    # Helper de inicialización y esquemas de SQLite.
│   ├── models/      # Modelos de datos (Transaction, Category).
│   └── repositories/# Capa de acceso a datos y consultas directas a la BD.
├── logic/
│   └── cubits/      # Cubits para manejar estados (informes, transacciones, etc.).
└── presentation/
    ├── screens/     # Pantallas principales (Dashboard, Reports, AddTransaction, etc.).
    └── widgets/     # Componentes visuales reutilizables (Tarjetas, selectores, botones).
```

---

## Instalación y ejecución

Sigue estos pasos para ejecutar el proyecto en tu entorno local:

### Requisitos Previos

Asegúrate de tener instalado el [SDK de Flutter](https://docs.flutter.dev/get-started/install) (versión compatible con Dart `^3.7.0`).

### Pasos

1.  **Clona este repositorio:**
    ```bash
    git clone https://github.com/TU_USUARIO/TU_REPOSITORIO.git
    cd AppGastos
    ```

2.  **Obtén las dependencias del proyecto:**
    ```bash
    flutter pub get
    ```

3.  **Conecta un dispositivo físico o inicia un emulador y ejecuta la app:**
    ```bash
    flutter run
    ```

---

## 📸 C<img width="747" height="1600" alt="3" src="https://github.com/user-attachments/assets/597b79d3-ea78-48c2-a5bd-7910d7a11cae" />
<img width="747" height="1600" alt="2" src="https://github.com/user-attachments/assets/4f139f4c-2272-4ce0-b31f-40ccd8ac22a9" />
<img width="750" height="1600" alt="1" src="https://github.com/user-attachments/assets/905d2c77-3040-49f2-a57e-9437546c11e8" />
apturas de Pantalla


| Dashboard | Informes y Filtros |
| :---: | :---: |
| ![Dashboard](https://via.placeholder.com/250x500.png?text=Dashboard) | ![Informes](https://via.placeholder.com/250x500.png?text=Informes) |

---

## Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo `LICENSE` para más detalles.
