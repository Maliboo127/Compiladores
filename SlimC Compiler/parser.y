/* parser.y - Análisis sintáctico (gramática) y semántico (tabla de símbolos) */
%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include "tabla_simbolos.h"

using namespace std;

int  yylex(void);
void yyerror(const char *msg);
extern FILE *yyin;
extern int yylineno, linea_tok, linea_prev_tok;

// ---------- Estado del análisis semántico ----------
static const char *cond_ctx = NULL;   // "if", "while" o "for" mientras se lee una condición
static int    tipo_decl = TIPO_INT;   // tipo de la declaración en curso
static int    decl_const = 0;         // 1 si la declaración lleva const
static int    func_tipo = TIPO_INT;   // tipo de retorno de la función en curso
static string func_nombre;
static bool   tiene_main = false, tiene_stdio = false;
static int    bloque_n = 0;           // para dar nombre único a cada bloque

static vector<string> pnom;           // parámetros del encabezado que se está leyendo
static vector<int>    ptip, plin;
static vector<int>    base_prof;      // profundidad de ámbitos al abrir cada bloque

// ---------- Acciones semánticas ----------

// #include <libreria.h>: solo importa <stdio.h> (habilita printf)
static void procesar_include(char *header) {
    if (strcmp(header, "<stdio.h>") == 0) tiene_stdio = true;
    free(header);
}

// #define NOMBRE valor
static void definir_macro(char *nombre_c, int tipo, int linea) {
    string nombre = nombre_c;
    free(nombre_c);
    if (ts_buscar_actual(nombre))
        error_semantico(linea, "macro '%s' ya definida.", nombre.c_str());
    else
        ts_insertar(nombre, CL_MACRO, (Tipo)tipo, true, linea);
}

static void agregar_param(int tipo, char *nombre, int linea) {
    pnom.push_back(nombre);
    ptip.push_back(tipo);
    plin.push_back(linea);
    free(nombre);
}

// Termina el encabezado: registra la función, abre su ámbito y registra sus parámetros
static void iniciar_funcion(int tipo, char *nombre_c, int linea) {
    string nombre = nombre_c;
    Simbolo *previo = ts_buscar_actual(nombre);
    func_tipo = tipo;
    func_nombre = nombre;
    if (previo) {
        error_semantico(linea, "redeclaración de '%s': ya existe en este ámbito (línea %d).",
                        nombre.c_str(), previo->linea);
    } else {
        Simbolo *f = ts_insertar(nombre, CL_FUNC, (Tipo)tipo, false, linea);
        f->aridad = (int)ptip.size();
        for (size_t i = 0; i < ptip.size(); i++) f->params.push_back((Tipo)ptip[i]);
    }
    if (nombre == "main") tiene_main = true;

    ts_abrir_ambito(nombre);              // los parámetros y el cuerpo comparten este ámbito
    base_prof.push_back(ts_profundidad());
    for (size_t i = 0; i < pnom.size(); i++) {
        if (ts_buscar_actual(pnom[i]))
            error_semantico(plin[i], "parámetro '%s' duplicado en la función '%s'.",
                            pnom[i].c_str(), nombre.c_str());
        else
            ts_insertar(pnom[i], CL_PARAM, (Tipo)ptip[i], false, plin[i]);
    }
}

static void terminar_funcion() {
    base_prof.pop_back();
    ts_cerrar_ambito();
}

static void abrir_bloque(const char *prefijo) {
    ts_abrir_ambito(string(prefijo) + "#" + to_string(++bloque_n));
    base_prof.push_back(ts_profundidad());
}

static void cerrar_bloque() {
    base_prof.pop_back();
    ts_cerrar_ambito();
}

// Declara una variable o constante. tipo_init = -1 si no tiene valor inicial.
static void declarar_var(char *nombre_c, int tipo_init, int linea) {
    string nombre = nombre_c;
    free(nombre_c);
    Simbolo *previo = ts_buscar_actual(nombre);
    if (previo) {
        error_semantico(linea, "redeclaración de '%s': ya existe en este ámbito (línea %d).",
                        nombre.c_str(), previo->linea);
        return;
    }
    if (decl_const && tipo_init < 0)
        error_semantico(linea, "la constante '%s' debe inicializarse al declararla.", nombre.c_str());
    if (tipo_init >= 0 && !ts_asignable((Tipo)tipo_decl, (Tipo)tipo_init))
        error_semantico(linea,
            "tipo incompatible en la inicialización de '%s' (se esperaba '%s', se recibió '%s').",
            nombre.c_str(), ts_nombre_tipo((Tipo)tipo_decl), ts_nombre_tipo((Tipo)tipo_init));
    ts_insertar(nombre, decl_const ? CL_CONST : CL_VAR, (Tipo)tipo_decl, decl_const != 0, linea);
}

// nombre = expr
static void asignar(char *nombre_c, int tipo_expr, int linea) {
    string nombre = nombre_c;
    free(nombre_c);
    Simbolo *s = ts_buscar(nombre);
    if (!s)
        error_semantico(linea, "variable '%s' no declarada en el ámbito actual.", nombre.c_str());
    else if (s->clase == CL_FUNC)
        error_semantico(linea, "'%s' es una función, no se le puede asignar un valor.", nombre.c_str());
    else if (s->es_const)
        error_semantico(linea, "no se puede asignar un valor a la constante '%s'.", nombre.c_str());
    else if (!ts_asignable(s->tipo, (Tipo)tipo_expr))
        error_semantico(linea,
            "tipo incompatible en la asignación a '%s' (se esperaba '%s', se recibió '%s').",
            nombre.c_str(), ts_nombre_tipo(s->tipo), ts_nombre_tipo((Tipo)tipo_expr));
}

// Uso de una variable en una expresión: devuelve su tipo
static int usar_variable(char *nombre_c, int linea) {
    string nombre = nombre_c;
    free(nombre_c);
    Simbolo *s = ts_buscar(nombre);
    if (!s) {
        if (cond_ctx)
            error_semantico(linea, "variable '%s' no declarada en condición '%s'.",
                            nombre.c_str(), cond_ctx);
        else
            error_semantico(linea, "variable '%s' no declarada en el ámbito actual.", nombre.c_str());
        return TIPO_ERR;
    }
    if (s->clase == CL_FUNC) {
        error_semantico(linea, "'%s' es una función; falta la lista de argumentos.", nombre.c_str());
        return TIPO_ERR;
    }
    return s->tipo;
}

// Llamada nombre(args): revisa existencia, aridad y tipos. Devuelve el tipo de retorno.
static int llamar_funcion(char *nombre_c, vector<int> *args, int linea) {
    string nombre = nombre_c;
    free(nombre_c);
    int n = (int)args->size();
    int tipo = TIPO_ERR;

    if (nombre == "printf") {                       // función de <stdio.h>
        tipo = TIPO_INT;
        if (!tiene_stdio)
            error_semantico(linea, "función 'printf' no declarada (falta #include <stdio.h>).");
        else if (n == 0 || ((*args)[0] != TIPO_STRING && (*args)[0] != TIPO_ERR))
            error_semantico(linea, "'printf' espera una cadena de formato como primer argumento.");
    } else {
        Simbolo *f = ts_buscar(nombre);
        if (!f) {
            error_semantico(linea, "función '%s' no declarada.", nombre.c_str());
        } else if (f->clase != CL_FUNC) {
            error_semantico(linea, "'%s' no es una función.", nombre.c_str());
        } else {
            tipo = f->tipo;
            if (n != f->aridad)
                error_semantico(linea, "la función '%s' espera %d argumento(s), pero recibió %d.",
                                nombre.c_str(), f->aridad, n);
            else
                for (int i = 0; i < n; i++)
                    if (!ts_asignable(f->params[i], (Tipo)(*args)[i]))
                        error_semantico(linea,
                            "tipo incompatible en argumento %d de '%s' (se esperaba '%s', se recibió '%s').",
                            i + 1, nombre.c_str(), ts_nombre_tipo(f->params[i]),
                            ts_nombre_tipo((Tipo)(*args)[i]));
        }
    }
    delete args;
    return tipo;
}

// Operadores binarios: los operandos deben ser numéricos. Devuelve double si alguno lo es.
static int tipo_binario(int a, int b, const char *op, int linea) {
    if (a == TIPO_STRING || b == TIPO_STRING) {
        error_semantico(linea, "los operandos de '%s' deben ser numéricos (int o double).", op);
        return TIPO_ERR;
    }
    if (a == TIPO_ERR || b == TIPO_ERR) return TIPO_ERR;
    return (a == TIPO_DOUBLE || b == TIPO_DOUBLE) ? TIPO_DOUBLE : TIPO_INT;
}

// La condición de if/while/for debe ser numérica; al terminar se limpia el contexto
static void verificar_cond(int tipo, int linea) {
    if (tipo == TIPO_STRING)
        error_semantico(linea, "la condición de '%s' debe ser de tipo numérico (int o double).", cond_ctx);
    cond_ctx = NULL;
}

// return: el valor debe ser compatible con el tipo de la función
static void verificar_retorno(int tipo, bool hay_valor, int linea) {
    if (!hay_valor)
        error_semantico(linea, "'return' sin valor en la función '%s' de tipo '%s'.",
                        func_nombre.c_str(), ts_nombre_tipo((Tipo)func_tipo));
    else if (!ts_asignable((Tipo)func_tipo, (Tipo)tipo))
        error_semantico(linea,
            "tipo de retorno incompatible en '%s' (se esperaba '%s', se recibió '%s').",
            func_nombre.c_str(), ts_nombre_tipo((Tipo)func_tipo), ts_nombre_tipo((Tipo)tipo));
}

// ---------- Recuperación de errores ----------

// error dentro de una función: cierra los ámbitos que quedaron abiertos
static void recuperar_sentencia() {
    cond_ctx = NULL;
    if (!base_prof.empty()) ts_truncar(base_prof.back());
}

// error fuera de las funciones: vuelve al ámbito global
static void recuperar_global() {
    cond_ctx = NULL;
    base_prof.clear();
    ts_truncar(1);
}
%}

%locations
%define parse.error verbose

%union {
    int    ival;
    double dval;
    char  *sval;
    int    tipo;
    std::vector<int> *args;   // tipos de los argumentos de una llamada
}

/* Los textos entre comillas son los nombres que salen en los mensajes de error */
%token END 0 "fin de archivo"
%token KW_INT "int"  KW_DOUBLE "double"  KW_CONST "const"
%token <sval> KW_MAIN "main"
%token KW_RETURN "return"  KW_IF "if"  KW_ELSE "else"  KW_WHILE "while"  KW_FOR "for"
%token TK_INCLUDE "#include"  TK_DEFINE "#define"
%token <sval> TK_HEADER "librería"
%token <sval> TK_ID "identificador"
%token <sval> TK_STRING "cadena"
%token <ival> TK_INT_LIT "constante entera"
%token <dval> TK_FLOAT_LIT "constante flotante"
%token OP_EQ "=="  OP_NE "!="  OP_LE "<="  OP_GE ">="  OP_AND "&&"  OP_OR "||"

/* Precedencia de operadores (de menor a mayor) */
%left OP_OR
%left OP_AND
%left OP_EQ OP_NE
%left '<' '>' OP_LE OP_GE
%left '+' '-'
%left '*' '/'
%right '!' UMINUS
%nonassoc LOWER_THAN_ELSE   // el else se une al if más cercano
%nonassoc KW_ELSE

%type <tipo> tipo expr llamada literal_define
%type <sval> nombre_funcion
%type <args> lista_args lista_args_ne

%%

/* ---------- Programa: directivas, constantes globales y funciones ---------- */

programa
    : /* vacío */
    | programa elemento
    ;

elemento
    : directiva
    | decl_global
    | funcion
    | error ';'   { recuperar_global(); yyerrok; }   // recuperación: salta hasta ';' o '}'
    | error '}'   { recuperar_global(); yyerrok; }
    ;

/* ---------- Preprocesador y constantes globales ---------- */

directiva
    : TK_INCLUDE TK_HEADER             { procesar_include($2); }
    | TK_DEFINE TK_ID literal_define   { definir_macro($2, $3, @2.first_line); }
    ;

literal_define
    : TK_INT_LIT          { $$ = TIPO_INT; }
    | TK_FLOAT_LIT        { $$ = TIPO_DOUBLE; }
    | TK_STRING           { $$ = TIPO_STRING; free($1); }
    | '-' TK_INT_LIT      { $$ = TIPO_INT; }
    | '-' TK_FLOAT_LIT    { $$ = TIPO_DOUBLE; }
    ;

decl_global
    : KW_CONST tipo { tipo_decl = $2; decl_const = 1; } lista_decl ';'
    ;

/* ---------- Declaraciones de variables ---------- */

tipo
    : KW_INT      { $$ = TIPO_INT; }
    | KW_DOUBLE   { $$ = TIPO_DOUBLE; }
    ;

decl_cabecera
    : tipo              { tipo_decl = $1; decl_const = 0; }
    | KW_CONST tipo     { tipo_decl = $2; decl_const = 1; }
    ;

lista_decl                                   // int a, b = 3;
    : decl_item
    | lista_decl ',' decl_item
    ;

decl_item
    : TK_ID                 { declarar_var($1, -1, @1.first_line); }
    | TK_ID '=' expr        { declarar_var($1, $3, @1.first_line); }
    ;

declaracion
    : decl_cabecera lista_decl ';'
    ;

/* ---------- Funciones (main incluido) ---------- */

nombre_funcion
    : TK_ID       { $$ = $1; }
    | KW_MAIN     { $$ = $1; }
    ;

funcion
    : tipo nombre_funcion '(' { pnom.clear(); ptip.clear(); plin.clear(); }
      lista_params ')'        { iniciar_funcion($1, $2, @2.first_line); }
      cuerpo_funcion          { terminar_funcion(); free($2); }
    ;

lista_params
    : /* vacío */
    | lista_params_ne
    ;

lista_params_ne
    : param
    | lista_params_ne ',' param
    ;

param
    : tipo TK_ID    { agregar_param($1, $2, @2.first_line); }
    ;

cuerpo_funcion                               // no abre ámbito: usa el de la función
    : '{' lista_sentencias '}'
    ;

/* ---------- Sentencias ---------- */

lista_sentencias
    : /* vacío */
    | lista_sentencias sentencia
    ;

bloque
    : '{' { abrir_bloque("bloque"); } lista_sentencias '}' { cerrar_bloque(); }
    ;

sentencia
    : declaracion
    | asignacion ';'
    | llamada ';'
    | sentencia_if
    | sentencia_while
    | sentencia_for
    | sentencia_return
    | bloque
    | ';'
    | error ';'     { recuperar_sentencia(); yyerrok; }   // recuperación: salta hasta ';'
    ;

asignacion
    : TK_ID '=' expr      { asignar($1, $3, @1.first_line); }
    ;

/* if e if-else. cond_ctx dice en qué condición estamos (para los mensajes de error) */
sentencia_if
    : if_cabecera sentencia %prec LOWER_THAN_ELSE
    | if_cabecera sentencia KW_ELSE sentencia
    ;

if_cabecera
    : KW_IF { cond_ctx = "if"; } condicion
    ;

sentencia_while
    : KW_WHILE { cond_ctx = "while"; } condicion sentencia
    ;

condicion
    : '(' expr ')'       { verificar_cond($2, @1.first_line); }
    | '(' error ')'      { cond_ctx = NULL; yyerrok; }   // recuperación: salta hasta ')'
    ;

/* for (inicio; condición; actualización): tiene su propio ámbito */
sentencia_for
    : KW_FOR '(' { abrir_bloque("for"); }
      for_init ';' for_cond ';' for_update ')' sentencia   { cerrar_bloque(); }
    ;

for_init
    : /* vacío */
    | decl_cabecera lista_decl
    | asignacion
    ;

for_cond
    : /* vacío */
    | marca_for expr     { verificar_cond($2, @2.first_line); }
    ;

marca_for
    : /* vacío */        { cond_ctx = "for"; }
    ;

for_update
    : /* vacío */
    | asignacion
    ;

sentencia_return
    : KW_RETURN expr ';'   { verificar_retorno($2, true, @1.first_line); }
    | KW_RETURN ';'        { verificar_retorno(TIPO_ERR, false, @1.first_line); }
    ;

/* ---------- Expresiones: cada una devuelve su tipo en $$ ---------- */

expr
    : expr '+' expr         { $$ = tipo_binario($1, $3, "+", @2.first_line); }
    | expr '-' expr         { $$ = tipo_binario($1, $3, "-", @2.first_line); }
    | expr '*' expr         { $$ = tipo_binario($1, $3, "*", @2.first_line); }
    | expr '/' expr         { $$ = tipo_binario($1, $3, "/", @2.first_line); }
    | expr '<' expr         { tipo_binario($1, $3, "<", @2.first_line);  $$ = TIPO_INT; }
    | expr '>' expr         { tipo_binario($1, $3, ">", @2.first_line);  $$ = TIPO_INT; }
    | expr OP_LE expr       { tipo_binario($1, $3, "<=", @2.first_line); $$ = TIPO_INT; }
    | expr OP_GE expr       { tipo_binario($1, $3, ">=", @2.first_line); $$ = TIPO_INT; }
    | expr OP_EQ expr       { tipo_binario($1, $3, "==", @2.first_line); $$ = TIPO_INT; }
    | expr OP_NE expr       { tipo_binario($1, $3, "!=", @2.first_line); $$ = TIPO_INT; }
    | expr OP_AND expr      { tipo_binario($1, $3, "&&", @2.first_line); $$ = TIPO_INT; }
    | expr OP_OR expr       { tipo_binario($1, $3, "||", @2.first_line); $$ = TIPO_INT; }
    | '!' expr              { $$ = TIPO_INT; }
    | '-' expr %prec UMINUS { $$ = $2; }
    | '(' expr ')'          { $$ = $2; }
    | llamada               { $$ = $1; }
    | TK_ID                 { $$ = usar_variable($1, @1.first_line); }
    | TK_INT_LIT            { $$ = TIPO_INT; }
    | TK_FLOAT_LIT          { $$ = TIPO_DOUBLE; }
    | TK_STRING             { $$ = TIPO_STRING; free($1); }
    ;

llamada
    : TK_ID '(' lista_args ')'   { $$ = llamar_funcion($1, $3, @1.first_line); }
    ;

lista_args                                   // guarda el tipo de cada argumento
    : /* vacío */      { $$ = new vector<int>; }
    | lista_args_ne    { $$ = $1; }
    ;

lista_args_ne
    : expr                      { $$ = new vector<int>(1, $1); }
    | lista_args_ne ',' expr    { $$ = $1; $$->push_back($3); }
    ;

%%

// Traduce el mensaje de error de Bison al español y calcula la línea
void yyerror(const char *s) {
    string msg = s;
    const char *cambios[][2] = { {"syntax error, unexpected ", "token inesperado "},
                                 {", expecting ", "; se esperaba "},
                                 {" or ", " o "}, {" or ", " o "}, {" or ", " o "} };
    for (auto &c : cambios) {
        size_t p = msg.find(c[0]);
        if (p != string::npos) msg.replace(p, strlen(c[0]), c[1]);
    }
    // si falta un ';' el error se nota en el token siguiente, pero está en la línea anterior
    int linea = yylloc.first_line;
    if (msg.find("';'") != string::npos && linea_prev_tok < linea) linea = linea_prev_tok;
    error_sintactico(linea, "%s.", msg.c_str());
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) { fprintf(stderr, "No se pudo abrir '%s'.\n", argv[1]); return 2; }
        printf("Analizando '%s'...\n\n", argv[1]);
    }

    ts_init();
    yyparse();

    // main pudo perderse por un error léxico o sintáctico, por eso solo se avisa si no hubo
    if (!tiene_main && n_err_lex + n_err_sint == 0)
        error_semantico(yylineno, "no se encontró la función 'main'.");

    ts_imprimir();
    ts_resumen();
    return (n_err_lex + n_err_sint + n_err_sem) ? 1 : 0;
}
