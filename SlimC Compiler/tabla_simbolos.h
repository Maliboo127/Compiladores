/* tabla_simbolos.h - Tabla de símbolos y reporte de errores */
#ifndef TABLA_SIMBOLOS_H
#define TABLA_SIMBOLOS_H

#include <string>
#include <vector>

// TIPO_ERR = "ya hubo un error aquí" (evita errores en cadena)
enum Tipo { TIPO_ERR = 0, TIPO_INT, TIPO_DOUBLE, TIPO_STRING };
enum Clase { CL_VAR, CL_PARAM, CL_CONST, CL_MACRO, CL_FUNC };

// Un renglón de la tabla
struct Simbolo {
    std::string nombre;
    Clase clase = CL_VAR;
    Tipo tipo = TIPO_ERR; // tipo de la variable o de retorno de la función
    std::string ambito; // "global", "main", "main.bloque#1"
    int aridad = 0; // funciones: número de parámetros
    std::vector<Tipo> params; // funciones: tipo de cada parámetro
    bool es_const = false; // const o macro (no se puede reasignar)
    int linea = 0;
};

// Errores: imprimen "Error <tipo> en línea N: ..." y los cuentan
extern int n_err_lex, n_err_sint, n_err_sem;
void error_lexico(int linea, const char *fmt, ...);
void error_sintactico(int linea, const char *fmt, ...);
void error_semantico(int linea, const char *fmt, ...);

// Ámbitos (pila): global > función > bloques
void ts_init();
void ts_abrir_ambito(const std::string &base);
void ts_cerrar_ambito();
int  ts_profundidad();
void ts_truncar(int profundidad); // cierra ámbitos hasta esa profundidad

// Símbolos
Simbolo *ts_buscar(const std::string &nombre); // ámbito actual y los de afuera; NULL si no existe
Simbolo *ts_buscar_actual(const std::string &nombre); // solo el ámbito actual
Simbolo *ts_insertar(const std::string &nombre, Clase clase, Tipo tipo, bool es_const, int linea);

// Tipos
const char *ts_nombre_tipo(Tipo t);
bool ts_asignable(Tipo destino, Tipo origen); // int <- double NO es compatible

// Salida final
void ts_imprimir();
void ts_resumen();

#endif