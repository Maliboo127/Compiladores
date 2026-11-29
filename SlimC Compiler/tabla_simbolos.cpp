// Tabla de símbolos y reporte de errores 
#include <cstdio>
#include <cstdarg>
#include <deque>
#include <string>
#include "tabla_simbolos.h"

using namespace std;

int n_err_lex = 0, n_err_sint = 0, n_err_sem = 0;

// Errores 
static void reportar(const char *tipo, int *contador, int linea, const char *fmt, va_list ap) {
    printf("Error %s en línea %d: ", tipo, linea);
    vprintf(fmt, ap);
    printf("\n");
    (*contador)++;
}

void error_lexico(int linea, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    reportar("léxico", &n_err_lex, linea, fmt, ap);
    va_end(ap);
}

void error_sintactico(int linea, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    reportar("sintáctico", &n_err_sint, linea, fmt, ap);
    va_end(ap);
}

void error_semantico(int linea, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    reportar("semántico", &n_err_sem, linea, fmt, ap);
    va_end(ap);
}

// Datos 
static vector<string> pila; // nombres de los ámbitos abiertos (el último es el actual)
static deque<Simbolo> tabla; // todos los símbolos, en orden de declaración

// Ámbitos 
void ts_init() { pila.assign(1, "global"); }

void ts_abrir_ambito(const string &base) {
    // los anidados se llaman "padre.hijo"; los que cuelgan del global, solo "hijo"
    pila.push_back(pila.size() == 1 ? base : pila.back() + "." + base);
}

void ts_cerrar_ambito() { if (pila.size() > 1) pila.pop_back(); }

int ts_profundidad() { return (int)pila.size(); }

void ts_truncar(int profundidad) {
    if (profundidad < 1) profundidad = 1;
    while ((int)pila.size() > profundidad) pila.pop_back();
}

// Símbolos 
static Simbolo *buscar_en(const string &nombre, const string &ambito) {
    for (int i = (int)tabla.size() - 1; i >= 0; i--)
        if (tabla[i].ambito == ambito && tabla[i].nombre == nombre) return &tabla[i];
    return NULL;
}

Simbolo *ts_buscar_actual(const string &nombre) { return buscar_en(nombre, pila.back()); }

// del ámbito más interno al global
Simbolo *ts_buscar(const string &nombre) {
    for (int d = (int)pila.size() - 1; d >= 0; d--) {
        Simbolo *s = buscar_en(nombre, pila[d]);
        if (s) return s;
    }
    return NULL;
}

Simbolo *ts_insertar(const string &nombre, Clase clase, Tipo tipo, bool es_const, int linea) {
    Simbolo s;
    s.nombre = nombre;
    s.clase = clase;
    s.tipo = tipo;
    s.es_const = es_const;
    s.linea = linea;
    s.ambito = pila.back();
    tabla.push_back(s);
    return &tabla.back();
}

// Tipos 
const char *ts_nombre_tipo(Tipo t) {
    switch (t) {
        case TIPO_INT:    return "int";
        case TIPO_DOUBLE: return "double";
        case TIPO_STRING: return "cadena";
        default:          return "error";
    }
}

// int <- int OK;  double <- int/double OK;  int <- double ERROR
bool ts_asignable(Tipo destino, Tipo origen) {
    if (destino == TIPO_ERR || origen == TIPO_ERR) return true;
    if (destino == TIPO_INT)    return origen == TIPO_INT;
    if (destino == TIPO_DOUBLE) return origen == TIPO_INT || origen == TIPO_DOUBLE;
    return false;
}

// Salida 
// imprime una columna contando caracteres (no bytes) para que los acentos no desalineen
static void col(const string &s, int ancho) {
    int chars = 0;
    for (size_t i = 0; i < s.size(); i++)
        if (((unsigned char)s[i] & 0xC0) != 0x80) chars++;
    printf("%s", s.c_str());
    for (int i = chars; i < ancho; i++) putchar(' ');
    putchar(' ');
}

static const char *nombre_clase(Clase c) {
    switch (c) {
        case CL_VAR:   return "variable";
        case CL_PARAM: return "parámetro";
        case CL_CONST: return "constante";
        case CL_MACRO: return "macro";
        default:       return "función";
    }
}

void ts_imprimir() {
    printf("\nTABLA DE SÍMBOLOS\n");
    col("Nombre", 14); col("Clase", 11); col("Tipo", 7);
    col("Ámbito", 12); col("Aridad/Const", 13); printf("Línea\n");
    for (int i = 0; i < 80; i++) putchar('-');
    putchar('\n');
    for (size_t i = 0; i < tabla.size(); i++) {
        const Simbolo &s = tabla[i];
        string extra = "-";
        if (s.clase == CL_FUNC) extra = "aridad=" + to_string(s.aridad);
        else if (s.es_const)    extra = "const";
        col(s.nombre, 14); col(nombre_clase(s.clase), 11);
        col(ts_nombre_tipo(s.tipo), 7); col(s.ambito, 12);
        col(extra, 13); printf("%d\n", s.linea);
    }
}

void ts_resumen() {
    int total = n_err_lex + n_err_sint + n_err_sem;
    printf("\nRESUMEN\n");
    printf("Errores léxicos: %d\n", n_err_lex);
    printf("Errores sintácticos: %d\n", n_err_sint);
    printf("Errores semánticos: %d\n", n_err_sem);
    printf("Total de errores: %d\n", total);
    printf("Resultado: %s\n", total == 0 ? "ACCEPT" : "REJECT");
}