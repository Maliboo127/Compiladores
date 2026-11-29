# SlimC Analyzer

Front-end (léxico, sintáctico y semántico) de un compilador ligero para un subconjunto de C, hecho con Flex y Bison y compilado como C++.

## Compilar y probar

Linux / macOS / WSL:

    make
    ./slimc correcto.c     # debe terminar en ACCEPT
    ./slimc errores.c      # debe reportar los 7 errores semánticos

Windows (win_flex / win_bison):

    win_bison -d -o parser.tab.cpp parser.y
    win_flex -o lex.yy.cpp lexer.l
    g++ -std=c++11 -o slimc parser.tab.cpp lex.yy.cpp tabla_simbolos.cpp
    .\slimc.exe correcto.c

## Archivos

- `lexer.l` – tokens, comentarios (`//` y `/* */`), directivas, operadores relacionales y lógicos.
- `parser.y` – gramática, `if`/`else`, `while`, `for`, recuperación de errores (`error` + `yyerrok`) y acciones semánticas.
- `tabla_simbolos.h/.cpp` – tabla de símbolos con ámbitos, reporte de errores y resumen final.
- `correcto.c`, `errores.c` – casos de prueba pedidos en la actividad.
- `tests/` – pruebas extra (programa válido con `for`, errores léxicos/sintácticos, más errores semánticos).
