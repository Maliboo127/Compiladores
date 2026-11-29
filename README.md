<div align="center">

# 🖥️ SlimC Compiler
<div align="center">
  <img src="Img/Logotipo circular del compilador SlimC.png" alt="SlimC Compiler Logo" width="350">
</div>

**Analizador léxico, sintáctico y semántico para un subconjunto del lenguaje C**

> Este proyecto corresponde a la **Actividad Integradora Final · Materia de Compiladores** . Su desarrollo busca aplicar los conceptos de análisis léxico, sintáctico y semántico mediante el uso de Flex y Bison.
</div>

---

## 👥 Equipo de desarrollo

| # | Nombre completo | Código | 
|:-:|-----------------|:------:|
| 1 | Arreola Reyes, Fernando de Jesús | _219524736_ | 
| 2 | Carlos Muro, Alberto de Jesús | _213543097_ |  
| 3 | De Alba Anaya, Santiago | _220081996_ |
| 4 | Sandoval García, Marlene Ximena | _219511456_ | 

---

## Descripción

**SlimC Compiler** es un compilador ligero (*light compiler*) diseñado para analizar un subconjunto del lenguaje C. Utiliza **Flex** y **Bison** para integrar las tres primeras fases del proceso de compilación:

| Fase | Qué hace |
|------|----------|
| **Análisis léxico** | Reconoce tokens, palabras reservadas, operadores, literales, directivas de preprocesador y comentarios. |
| **Análisis sintáctico** | Valida la estructura del programa mediante reglas gramaticales: declaraciones, funciones y sentencias selectivas e iterativas. |
| **Análisis semántico** | Revisa ámbitos, tipos de datos, aridad de funciones, constantes y tabla de símbolos. |

> **Alcance:** el proyecto se enfoca exclusivamente en el *front-end* del compilador. No contempla la generación de código objeto.

---

## Objetivo

Extender y consolidar un analizador para un subconjunto de C, capaz de:

- Reconocer las estructuras del lenguaje.
- Validar su organización.
- Detectar errores **léxicos, sintácticos y semánticos**.
- Mostrar mensajes descriptivos con el **número de línea** correspondiente.

---

## Cómo ejecutarlo
 
### 1. Requisitos
 
Necesitas **Flex**, **Bison**, **g++** y **Make**.
 
| Sistema | Instalación |
|---------|-------------|
| Ubuntu / Debian / WSL | `sudo apt update && sudo apt install flex bison g++ make` |
| macOS | `xcode-select --install` y `brew install flex bison` |
| Windows | [win_flex_bison](https://github.com/lexxmark/winflexbison) y [MinGW-w64](https://www.mingw-w64.org/) (`g++`) |
 
### 2. Compilar y ejecutar
 
**Linux / macOS / WSL**
 
```bash
# 1. Entra a la carpeta del proyecto
cd "SlimC Compiler"
 
# 2. Compila (genera el ejecutable ./slimc)
make
 
# 3. Analiza un programa válido (debe terminar en ACCEPT)
./slimc correcto.c
 
# 4. Analiza un programa con errores (reporta 7 errores semánticos)
./slimc errores.c
```
 
Atajo para correr ambos casos de prueba de una vez:
 
```bash
make test
```
 
**Windows (PowerShell / CMD)**
 
```bat
win_bison -d -o parser.tab.cpp parser.y
win_flex -o lex.yy.cpp lexer.l
g++ -std=c++11 -o slimc parser.tab.cpp lex.yy.cpp tabla_simbolos.cpp
.\slimc.exe correcto.c
```
 
### 3. Analizar tus propios archivos
 
```bash
./slimc ruta/al/programa.c
```
 
Al terminar, el analizador imprime la **tabla de símbolos** y un **resumen de errores** (léxicos, sintácticos y semánticos) con su número de línea. El programa devuelve código de salida `0` si no hay errores y `1` si encontró alguno.
 
### 4. Casos de prueba extra
 
```bash
./slimc tests/extra_valido.c          # código válido adicional
./slimc tests/errores_extra.c         # errores léxicos y sintácticos
./slimc tests/errores_semanticos2.c   # más errores semánticos
```
 
### 5. Limpiar archivos generados
 
```bash
make clean
```
---

## Flujo de análisis

```mermaid
flowchart TD
    A(["📄 Código fuente (.c)"]) --> B[" <b>Análisis léxico</b><br/>Flex · lexer.l<br/><i>tokens y número de línea</i>"]
    B -->|flujo de tokens| C[" <b>Análisis sintáctico</b><br/>Bison · parser.y<br/><i>gramática y recuperación de errores</i>"]
    C -->|estructura válida| D[" <b>Análisis semántico</b><br/>Tabla de símbolos<br/><i>ámbitos, tipos y aridad</i>"]
    D --> E(["📋 Reporte de análisis y errores"])

    classDef source fill:#E8F0FE,stroke:#4285F4,stroke-width:2px,color:#1a1a1a;
    classDef lex fill:#FFF4E5,stroke:#F29900,stroke-width:2px,color:#1a1a1a;
    classDef syn fill:#E6F4EA,stroke:#34A853,stroke-width:2px,color:#1a1a1a;
    classDef sem fill:#F3E8FD,stroke:#9334E6,stroke-width:2px,color:#1a1a1a;
    classDef out fill:#FCE8E6,stroke:#EA4335,stroke-width:2px,color:#1a1a1a;

    class A source;
    class B lex;
    class C syn;
    class D sem;
    class E out;
```

El resultado es la validación de la estructura y coherencia semántica del código fuente, junto con el reporte de los errores identificados.

---

## 📁 Estructura del proyecto

```text
SlimC Compiler
├── tests/
│   ├── correcto.c
│   ├── extra_valido.c
│   ├── errores.c
│   ├── errores_extra.c
│   └── errores_semanticos2.c
├── lexer.l
├── parser.y
├── tabla_simbolos.cpp
├── tabla_simbolos.h
├── Makefile
└── README.md
```

### Descripción de archivos principales

| Archivo | Descripción |
|---------|-------------|
| `lexer.l` | Reglas para el reconocimiento de tokens durante el análisis léxico. |
| `parser.y` | Gramática del lenguaje, reglas sintácticas, recuperación de errores y acciones semánticas. |
| `tabla_simbolos.h` | Declara las estructuras y funciones de la tabla de símbolos. |
| `tabla_simbolos.cpp` | Implementa la funcionalidad de la tabla de símbolos. |
| `Makefile` | Automatiza el proceso de compilación. |
| `tests/` | Programas utilizados para probar el analizador. |

---

## Pruebas

Los archivos de prueba están en la carpeta `tests/`. Incluyen programas válidos y programas con errores para comprobar el comportamiento del analizador.

| Archivo | Propósito |
|---------|-----------|
| `correcto.c` | Caso válido que integra las estructuras principales del subconjunto de C. |
| `extra_valido.c` | Caso adicional de código válido. |
| `errores.c` | Caso con errores. |
| `errores_extra.c` | Caso adicional para la detección de errores. |
| `errores_semanticos2.c` | Caso enfocado en errores semánticos. |

**Los casos permiten comprobar, entre otros aspectos:**

- Definición duplicada de macros.
- Asignación a constantes.
- Número incorrecto de argumentos en llamadas a funciones.
- Uso de variables no declaradas o fuera de ámbito.
- Argumentos con tipos incompatibles.
- Variables no declaradas dentro de condiciones selectivas o iterativas.

---

## Tecnologías y herramientas

| Tecnología | Uso |
|------------|-----|
| **C** | Lenguaje de los programas de prueba. |
| **C++** | Implementación de los componentes de la tabla de símbolos. |
| **Flex** | Generación del analizador léxico a partir de `lexer.l`. |
| **Bison** | Generación del analizador sintáctico a partir de `parser.y`, con reglas gramaticales y acciones semánticas. |
| **Make** | Automatización de la compilación mediante el `Makefile`. |

---


<div align="center">

**SlimC Compiler** · Proyecto académico

*Análisis, validación y detección de errores en un subconjunto de C.*

</div>
