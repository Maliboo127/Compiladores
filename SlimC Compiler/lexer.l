/* lexer.l - Análisis léxico: convierte el texto del programa en tokens */
%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "tabla_simbolos.h"
#include "parser.tab.hpp"

int linea_tok = 1, linea_prev_tok = 1;   // línea del token actual y del anterior
static int linea_coment = 1;             // línea donde empezó un comentario multilínea

// guarda la línea de cada lexema (el parser la usa como @n.first_line)
#define YY_USER_ACTION { yylloc.first_line = yylloc.last_line = yylineno; }

// entrega un token al parser
#define DEVOLVER(t) do { linea_prev_tok = linea_tok; linea_tok = yylineno; return (t); } while (0)
%}

%option noyywrap yylineno nounput noinput
%x COMENT INC

ID      [a-zA-Z_][a-zA-Z0-9_]*
DIGITO  [0-9]

%%

 /* espacios y comentarios (se ignoran) */
[ \t\r\n]+               { }
"//".*                   { }
"/*"                     { linea_coment = yylineno; BEGIN(COMENT); }
<COMENT>"*/"             { BEGIN(INITIAL); }
<COMENT>.|\n             { }
<COMENT><<EOF>>          { error_lexico(linea_coment, "comentario '/*' sin cerrar.");
                           BEGIN(INITIAL); yyterminate(); }

 /* directivas: después de #include se espera <libreria.h> */
"#include"               { BEGIN(INC); DEVOLVER(TK_INCLUDE); }
"#define"                { DEVOLVER(TK_DEFINE); }
<INC>[ \t]+              { }
<INC>"<"[A-Za-z0-9_./]+">"  { BEGIN(INITIAL); yylval.sval = strdup(yytext); DEVOLVER(TK_HEADER); }
<INC>.|\n                { error_lexico(yytext[0] == '\n' ? yylineno - 1 : yylineno,
                                        "se esperaba <libreria.h> después de #include.");
                           BEGIN(INITIAL); }

 /* palabras reservadas (antes que los identificadores) */
"int"                    { DEVOLVER(KW_INT); }
"double"                 { DEVOLVER(KW_DOUBLE); }
"const"                  { DEVOLVER(KW_CONST); }
"main"                   { yylval.sval = strdup(yytext); DEVOLVER(KW_MAIN); }
"return"                 { DEVOLVER(KW_RETURN); }
"if"                     { DEVOLVER(KW_IF); }
"else"                   { DEVOLVER(KW_ELSE); }
"while"                  { DEVOLVER(KW_WHILE); }
"for"                    { DEVOLVER(KW_FOR); }

 /* identificadores */
{ID}                     { yylval.sval = strdup(yytext); DEVOLVER(TK_ID); }

 /* números: flotantes (2.5), enteros (4) y mal formados (12abc) */
{DIGITO}+"."{DIGITO}+    { yylval.dval = atof(yytext); DEVOLVER(TK_FLOAT_LIT); }
{DIGITO}+                { yylval.ival = atoi(yytext); DEVOLVER(TK_INT_LIT); }
{DIGITO}+[a-zA-Z_][a-zA-Z0-9_]*  { error_lexico(yylineno, "número o identificador mal formado '%s'.", yytext);
                           yylval.ival = 0; DEVOLVER(TK_INT_LIT); }

 /* cadenas: con comilla de cierre y sin ella */
\"([^"\\\n]|\\.)*\"      { yylval.sval = strdup(yytext); DEVOLVER(TK_STRING); }
\"([^"\\\n]|\\.)*        { error_lexico(yylineno, "cadena sin cerrar."); }

 /* operadores de dos letras */
"=="                     { DEVOLVER(OP_EQ); }
"!="                     { DEVOLVER(OP_NE); }
"<="                     { DEVOLVER(OP_LE); }
">="                     { DEVOLVER(OP_GE); }
"&&"                     { DEVOLVER(OP_AND); }
"||"                     { DEVOLVER(OP_OR); }

 /* operadores y delimitadores de una letra */
[-+*/=<>!(){};,]         { DEVOLVER(yytext[0]); }

 /* cualquier otro caracter es un error léxico */
.                        { error_lexico(yylineno, "carácter no reconocido '%s'.", yytext); }

%%
