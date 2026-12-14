# EvolWave

Este es un repositorio de tareas, aquí se ecuentran implementados diversos algoritmos del cómputo evolutivo,
los mismos fueron vistos en la clase de Cómputo evolutivo y bioinspirado B26.

![Godot Engine](https://img.shields.io/badge/Godot-4.7.1%2B-478cbf?style=for-the-badge&logo=godot-engine&logoColor=white)
![Algoritmos Evolutivos](https://img.shields.io/badge/Algoritmos-10%20Versiones-brightgreen?style=for-the-badge)
![Funciones Benchmark](https://img.shields.io/badge/Benchmark-10%20Funciones-orange?style=for-the-badge)

Este proyecto es un entorno visual e interactivo desarrollado en **Godot Engine** para probar, comparar y graficar el comportamiento de diversos algoritmos evolutivos y una hiperheurística sobre funciones *benchmark*.

---

## ✨ ¿Qué incluye este proyecto?

* **10 versiones distintas** de algoritmos evolutivos.
* **10 funciones Benchmark** para evaluar el rendimiento.
* **Gráfica de convergencia hecha desde cero** directamente en Godot.
* **Estadísticas detalladas en consola** al finalizar cada ejecución (mejor promedio y mejor resultado total).
* **1 Hiperheurística** lista para probar y configurar.

---

## 📋 Requisitos

* **Godot Engine 4.7.1** o superior (compatible con versiones `> 4.7.1`).

---

## 🚀 Primeros pasos: ¿Cómo probar el proyecto?

Si nunca has usado Godot, no te preocupes. Sigue estos pasos para ejecutar las pruebas en pocos minutos:

1. **Descarga Godot:** Ve a la [página oficial de Godot](https://godotengine.org/) y descarga la versión 4.7.1 (o superior). No requiere instalación, solo descomprime y ejecuta el programa.
2. **Obtén el proyecto:** Clona este repositorio o descárgalo como archivo `.zip` (y descomprímelo en tu computadora).
3. **Importa el proyecto:** Abre Godot, haz clic en el botón **"Importar"** (o *Import*), busca la carpeta donde guardaste el proyecto, selecciona el archivo `project.godot` y ábrelo.
4. **Abre una escena de prueba:** Al iniciar, el editor aparecerá vacío. En el panel **"Sistema de Archivos"** (esquina inferior izquierda), navega a la carpeta `Escenas/Test` y haz doble clic en cualquiera de los archivos `.tscn` descritos abajo.
5. **Ejecuta la prueba:** Una vez abierta la escena, presiona la tecla **`F6`** (o haz clic en el ícono de *claqueta/reproducir escena actual* en la esquina superior derecha).

### 🧪 Escenas de prueba disponibles (`Escenas/Test/`)

#### 1. `UnaCorrida.tscn`
Ideal para visualizar la gráfica de una sola ejecución del algoritmo que elijas. Ya viene con un algoritmo precargado de ejemplo; solo ábrela y presiona `F6`.
<p align="center">
  <img src="Capturas/UnaCorrida_run.png" width="700" alt="Ejecución de UnaCorrida">
</p>

#### 2. `TestCOA.tscn`
Compara el comportamiento de **6 algoritmos** (incluyendo COA con las especificaciones en las que mejor se desempeña). Al finalizar, revisa la **consola de salida** (panel inferior de Godot) para ver el mejor promedio de cada algoritmo, así como el mejor individuo encontrado y su resultado.
<p align="center">
  <img src="Capturas/TestCOA_run.png" width="700" alt="Ejecución de TestCOA">
</p>

#### 3. `HyperTest.tscn`
Permite evaluar el desempeño de la **hiperheurística**. Toda la información de la ejecución y su comportamiento se imprime en la consola de salida.
<p align="center">
  <img src="Capturas/HyperTest_run.png" width="700" alt="Ejecución de HyperTest">
</p>

#### 4. `Test.tscn`
Escena minimalista diseñada para probar el comportamiento de un algoritmo de forma aislada, ideal para fases de desarrollo o pruebas rápidas.
<p align="center">
  <img src="Capturas/TestRun_run.png" width="700" alt="Ejecución de TestRun">
</p>

> [!WARNING]
> **Recomendación:** Evita modificar las escenas que se encuentran fuera de la carpeta `Escenas/Test`, ya que podrías alterar el funcionamiento interno de los objetos y las gráficas.

---

## 🛠️ ¿Cómo usar y configurar las pruebas?

En Godot, los elementos de una escena se llaman **Nodos** (aparecen en el panel izquierdo llamado *Escena*). Al hacer clic en cualquier nodo, sus propiedades editables aparecen en el panel derecho llamado **Inspector**.

### Modificar algoritmos e hiperparámetros
Al seleccionar un nodo de prueba (por ejemplo, el nodo `Test` dentro de `TesRun.tscn`), verás en el **Inspector** todas las características configurables. En la sección **"Parámetros del Algoritmo"** podrás elegir qué algoritmo ejecutar y ajustar sus hiperparámetros.

<p align="center">
  <img src="Capturas/AlgoritmosSeleccionables_inspector.png" width="450" alt="Selección de algoritmos en el Inspector">
</p>

> [!NOTE]
> Algunos algoritmos están encapsulados dentro de un mismo script. Por ejemplo, **MBO** incluye también la variante **DE-LSMBO** (activable mediante una casilla en el Inspector), y lo mismo ocurre con las **Estrategias Evolutivas (ES)**. En total, tienes acceso a **10 algoritmos**.

### Configurar la gráfica de convergencia
Si deseas graficar y comparar varios algoritmos en una misma gráfica, sigue estos pasos:

1. Crea un nodo **`Line2D`** por cada algoritmo o prueba que quieras graficar.
2. Nómbralo como el algoritmo, asígnale el **color** que prefieras y configura su anchura (se recomienda **`0.7`**).
3. Asigna el script **`Ploty.gd`** a ese nodo `Line2D`.
4. En el Inspector, configura el **número de corridas** (la gráfica mostrará el promedio de los mejores valores obtenidos en esas corridas).
5. Se recomienda **desmarcar** la casilla `stop_end`.
6. Selecciona y configura el algoritmo a utilizar en las opciones que aparecerán en el Inspector.
7. Selecciona el nodo **`PlotLineas`** y configura el valor mínimo a mostrar en la gráfica (por defecto es `$10^{-5}$`).
8. **¡Paso importante!** Dentro del nodo `PlotLineas`, busca el parámetro **`Lineas`** (un *Array*) y asigna ahí cada uno de los nodos `Line2D` que creaste.

<p align="center">
  <img src="Capturas/PlotLinea_Inspector.png" width="450" alt="Configuración de PlotLinea en el Inspector">
</p>

### Configurar la Hiperheurística
Para probar la hiperheurística, simplemente selecciona el nodo **`HyperTest`** y ajusta las propiedades de la prueba directamente desde el Inspector.

<p align="center">
  <img src="Capturas/HyperTest_inspector.png" width="450" alt="Configuración de HyperTest en el Inspector">
</p>

---

## 🎨 Crea tu propia prueba y personaliza la gráfica

¡No estás limitado a las escenas de ejemplo! Puedes crear tus propias escenas desde cero:
1. Crea una nueva escena 2D en Godot.
2. Arrastra el archivo **`PlotLinea.tscn`** desde el *Sistema de Archivos* hacia el centro de tu nueva escena.
3. A partir de ahí, agrega tantos nodos `Line2D` como necesites y configúralos a tu gusto.

### Personalizar los colores de la gráfica
Incluso puedes cambiar el aspecto visual del fondo y las divisiones de la gráfica modificando su material:
* **Ruta del nodo:** `PlotLinea` → `Fondo` → `Grafica` (nodo `Sprite2D`)
* **En el Inspector:** `Material` → `Material` → `Fondo / Color Div`

<p align="center">
  <img src="Capturas/Grafica_inspector.png" width="450" alt="Personalización de colores de la gráfica">
</p>

---

## 📂 Estructura del proyecto

Si deseas explorar o modificar el código fuente, aquí es donde se encuentra todo:

```text
📁 Proyecto/
├── 📁 Algoritmos/          # Código fuente de los 10 algoritmos evolutivos y funciones benchmark
├── 📁 Capturas/            # Imágenes utilizadas en esta documentación
└── 📁 Escenas/
    ├── 📁 Graficas/        # Lógica y nodos del sistema de graficación hecho desde cero
    ├── 📁 HiperHeur/       # Implementación y escenas de la hiperheurística
    └── 📁 Test/            # Escenas listas para ejecutar y probar el proyecto
```

---

¡Explora, experimenta con los parámetros y **diviértete**! 🚀