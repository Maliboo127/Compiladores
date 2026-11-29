<div align="center">

# 🖥️ SlimC Compiler

**Analizador léxico, sintáctico y semántico para un subconjunto del lenguaje C**

*Proyecto final · Materia de Compiladores*

</div>

---

## 👥 Equipo de desarrollo

| # | Nombre completo | Código | Correo institucional |
|:-:|-----------------|:------:|----------------------|
| 1 | Arreola Reyes, Fernando de Jesús | _000000000_ | _correo@alumnos.udg.mx_ | 
| 2 | Carlos Muro, Alberto de Jesús | _000000000_ | _correo@alumnos.udg.mx_ | 
| 3 | De Alba Anaya, Santiago | _000000000_ | _correo@alumnos.udg.mx_ | 
| 4 | Sandoval García, Marlene Ximena | _219511456_ | _marlene.sandoval5114@alumnos.udg.mx_ | 

---

## 📑 Contenido

- [Equipo de desarrollo](#-equipo-de-desarrollo)
- [Descripción](#-descripción)
- [Objetivo](#-objetivo)
- [Funcionalidades](#️-funcionalidades)
- [Flujo de análisis](#-flujo-de-análisis)
- [Estructura del proyecto](#-estructura-del-proyecto)
- [Pruebas](#-pruebas)
- [Tecnologías y herramientas](#-tecnologías-y-herramientas)
- [Contexto académico](#-contexto-académico)

---

## 📌 Descripción

**SlimC Compiler** es un compilador ligero (*light compiler*) diseñado para analizar un subconjunto del lenguaje C. Utiliza **Flex** y **Bison** para integrar las tres primeras fases del proceso de compilación:

| Fase | Qué hace |
|------|----------|
| 🔎 **Análisis léxico** | Reconoce tokens, palabras reservadas, operadores, literales, directivas de preprocesador y comentarios. |
| 🌳 **Análisis sintáctico** | Valida la estructura del programa mediante reglas gramaticales: declaraciones, funciones y sentencias selectivas e iterativas. |
| 🧠 **Análisis semántico** | Revisa ámbitos, tipos de datos, aridad de funciones, constantes y tabla de símbolos. |

> **Alcance:** el proyecto se enfoca exclusivamente en el *front-end* del compilador. No contempla la generación de código objeto.

---

## 🎯 Objetivo

Extender y consolidar un analizador para un subconjunto de C, capaz de:

- Reconocer las estructuras del lenguaje.
- Validar su organización.
- Detectar errores **léxicos, sintácticos y semánticos**.
- Mostrar mensajes descriptivos con el **número de línea** correspondiente.

---

## ⚙️ Funcionalidades

### 1. 🔎 Análisis léxico

- Directivas `#include` y `#define`.
- Palabras reservadas y tipos de datos: `int`, `double`, `const`, `main`, `return`.
- Identificadores y literales enteros, flotantes y de cadena.
- Operadores aritméticos, relacionales y lógicos.
- Delimitadores y símbolos del lenguaje.
- Comentarios de una línea (`//`) y multilínea (`/* ... */`).
- Seguimiento del número de línea mediante `yylineno`.

### 2. 🌳 Análisis sintáctico

- Inclusión de librerías y definición de macros.
- Declaración de constantes globales tipadas.
- Declaración y definición de funciones `int` y `double`.
- Función principal `int main()`.
- Declaración e inicialización de variables locales.
- Llamadas a funciones como expresiones o sentencias.
- Sentencias `return`.
- Estructuras selectivas: `if` e `if-else`.
- Estructuras iterativas: `while` o `for`.
- Recuperación de errores sintácticos para continuar el análisis y reportar múltiples fallos.

### 3. 🧠 Análisis semántico y tabla de símbolos

- Detección de variables no declaradas o fuera de ámbito.
- Validación de la cantidad de argumentos en llamadas a funciones.
- Compatibilidad de tipos (`int` y `double`).
- Detección de redeclaraciones en un mismo ámbito.
- Protección de constantes (`const`) y macros (`#define`).
- Validación de variables y tipos usados en condiciones `if` y `while`.
- Verificación de compatibilidad del tipo de retorno de las funciones.
- Impresión de la tabla de símbolos y resumen de errores detectados.

---

## 🔄 Flujo de análisis

```mermaid
flowchart TD
    A(["📄 Código fuente (.c)"]) --> B["🔎 <b>Análisis léxico</b><br/>Flex · lexer.l<br/><i>tokens y número de línea</i>"]
    B -->|flujo de tokens| C["🌳 <b>Análisis sintáctico</b><br/>Bison · parser.y<br/><i>gramática y recuperación de errores</i>"]
    C -->|estructura válida| D["🧠 <b>Análisis semántico</b><br/>Tabla de símbolos<br/><i>ámbitos, tipos y aridad</i>"]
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
proyecto-final-slimc-cpp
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

## 🧪 Pruebas

Los archivos de prueba están en la carpeta `tests/`. Incluyen programas válidos y programas con errores para comprobar el comportamiento del analizador.

| Archivo | Propósito |
|---------|-----------|
| `correcto.c` | ✅ Caso válido que integra las estructuras principales del subconjunto de C. |
| `extra_valido.c` | ✅ Caso adicional de código válido. |
| `errores.c` | ❌ Caso con errores. |
| `errores_extra.c` | ❌ Caso adicional para la detección de errores. |
| `errores_semanticos2.c` | ❌ Caso enfocado en errores semánticos. |

**Los casos permiten comprobar, entre otros aspectos:**

- Definición duplicada de macros.
- Asignación a constantes.
- Número incorrecto de argumentos en llamadas a funciones.
- Uso de variables no declaradas o fuera de ámbito.
- Argumentos con tipos incompatibles.
- Variables no declaradas dentro de condiciones selectivas o iterativas.

---

## 🧰 Tecnologías y herramientas

| Tecnología | Uso |
|------------|-----|
| **C** | Lenguaje de los programas de prueba. |
| **C++** | Implementación de los componentes de la tabla de símbolos. |
| **Flex** | Generación del analizador léxico a partir de `lexer.l`. |
| **Bison** | Generación del analizador sintáctico a partir de `parser.y`, con reglas gramaticales y acciones semánticas. |
| **Make** | Automatización de la compilación mediante el `Makefile`. |

---

## 📚 Contexto académico

Este proyecto corresponde a la **Actividad Integradora Final** de la materia de Compiladores. Su desarrollo busca aplicar los conceptos de análisis léxico, sintáctico y semántico mediante el uso de Flex y Bison.

---

<div align="center">

**SlimC Compiler** · Proyecto académico

*Análisis, validación y detección de errores en un subconjunto de C.*

</div>
