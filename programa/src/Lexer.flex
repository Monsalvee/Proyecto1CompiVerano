/*
 * Analizador léxico del lenguaje imperativo del Anexo I.
 * JFlex genera la clase Lexer; los tipos de token vienen de sym.java (CUP).
 *
 * Entrada: un flujo de caracteres Unicode, leído de izquierda a derecha.
 * Salida: objetos Symbol con tipo, lexema y posición, disponibles mediante
 * next_token(); los errores se consultan con getErrores().
 * Restricciones: reconoce únicamente los patrones y caracteres especificados
 * aquí; las posiciones que entrega token() empiezan en 1. Al hallar un error,
 * descarta el resto de esa línea y continúa en la siguiente.
 */
package analizador;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java_cup.runtime.Symbol;

%%

/* Opciones de generación: clase pública Lexer, Unicode, posiciones y API CUP. */
%public
%class Lexer
%unicode
%line
%column
%cup

%{
    /* Estado de salida del escáner: errores léxicos encontrados durante el recorrido. */
    private final List<ErrorLexico> errores = new ArrayList<>();

    /* Devuelve una vista de solo lectura para que los clientes no alteren el resultado. */
    public List<ErrorLexico> getErrores() {
        return Collections.unmodifiableList(errores);
    }

    /*
     * Construye la salida estándar de CUP: tipo, línea, columna y lexema.
     * Entrada: código de terminal y lexema actual de JFlex.
     * Restricción: JFlex cuenta posiciones desde 0; el analizador las expone desde 1.
     */
    private Symbol token(int tipo) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1, yytext());
    }

    /*
     * Registra el lexema problemático y activa el descarte hasta el fin de línea.
     * Entrada: descripción y texto asociado al error.
     * Salida: agrega un ErrorLexico; no produce un token para el lexema inválido.
     */
    private void error(String descripcion, String lexema) {
        errores.add(new ErrorLexico(descripcion, lexema, yyline + 1, yycolumn + 1));
        yybegin(PANICO);
    }
%}

/* Estado exclusivo de recuperación: solo se aplican las reglas de descarte abajo. */
%x PANICO

/*
 * Definiciones léxicas reutilizables.
 * Entrada: caracteres del flujo. Salida: coincidencias que las reglas traducen
 * a tokens, ignoran como comentarios/espacios o clasifican como errores.
 * Las formas aceptadas son deliberadamente simples: identificadores ASCII;
 * enteros cero o sin ceros iniciales (con signo opcional); flotantes con parte
 * entera sin ceros iniciales, signo opcional y uno o más dígitos fraccionarios; un carácter por
 * literal char; cadenas sin saltos de línea ni escapes definidos aquí.
 */
FinLinea       = \r\n | \r | \n
Espacio        = [ \t\f\r\n]+

Letra          = [a-zA-Z]
Digito         = [0-9]
Identificador  = ({Letra} | "_") ({Letra} | {Digito} | "_")*

LitEntero      = 0|[+-]?[1-9][0-9]*
LitFlotante    = [+-]?(0|[1-9][0-9]*)\.[0-9]+
LitCaracter    = "'" [^'\r\n] "'"
LitCadena      = \" [^\"\r\n]* \"

ComentLinea    = "|" [^\r\n]*
ComentBloque   = "¡" [^!]* "!"

/*
 * Patrones de error, probados en el estado normal.
 * Restricciones: delimitadores de carácter/cadena no pueden cruzar líneas;
 * un comentario de bloque debe terminar en "!"; los identificadores no pueden
 * iniciar con dígitos y a continuación contener letras o "_".
 */
IdentificadorMalformado = {Digito}+ ({Letra} | "_") ({Letra} | {Digito} | "_")*
NumeroInvalido     = {Digito} ({Letra} | {Digito} | "_" | ".")*
CaracterInvalido   = "'" [^'\r\n]* "'"
CaracterSinCerrar  = "'" [^'\r\n]*
CadenaSinCerrar    = \" [^\"\r\n]*
ComentSinCerrar    = "¡" [^!]*

%%

/*
 * Reglas del estado inicial. JFlex selecciona primero la coincidencia más larga
 * y, en empate, la regla anterior. Los patrones que devuelven token() producen
 * terminales de sym.java; espacios y comentarios no generan salida.
 */
<YYINITIAL> {

  /* Espacios y comentarios completos se consumen sin producir tokens. */
  {Espacio}        { }
  {ComentLinea}    { }
  {ComentBloque}   { }

  /* Palabras reservadas: preceden a Identificador para devolver terminales propios. */
  "glob"           { return token(sym.GLOB); }
  "loc"            { return token(sym.LOC); }
  "gift"           { return token(sym.GIFT); }
  "coal"           { return token(sym.COAL); }
  "navidad"        { return token(sym.NAVIDAD); }

  "int"            { return token(sym.INT); }
  "float"          { return token(sym.FLOAT); }
  "bool"           { return token(sym.BOOL); }
  "char"           { return token(sym.CHAR); }
  "string"         { return token(sym.STRING); }

  "if"             { return token(sym.IF); }
  "elif"           { return token(sym.ELIF); }
  "else"           { return token(sym.ELSE); }
  "loop"           { return token(sym.LOOP); }
  "exit"           { return token(sym.EXIT); }
  "when"           { return token(sym.WHEN); }
  "end"            { return token(sym.END); }
  "switch"         { return token(sym.SWITCH); }
  "case"           { return token(sym.CASE); }
  "default"        { return token(sym.DEFAULT); }
  "return"         { return token(sym.RETURN); }
  "break"          { return token(sym.BREAK); }

  "show"           { return token(sym.SHOW); }
  "get"            { return token(sym.GET); }

  "pot"            { return token(sym.POTENCIA); }
  "mod"            { return token(sym.MODULO); }

  /* Literales válidos; el lexema original se conserva en Symbol.value. */
  "true"           { return token(sym.LIT_TRUE); }
  "false"          { return token(sym.LIT_FALSE); }
  {LitEntero}      { return token(sym.LIT_ENTERO); }
  {LitFlotante}    { return token(sym.LIT_FLOTANTE); }
  {LitCaracter}    { return token(sym.LIT_CARACTER); }
  {LitCadena}      { return token(sym.LIT_CADENA); }

  {Identificador}  { return token(sym.IDENTIFICADOR); }

  /* Operadores: las formas de varios caracteres se resuelven por máxima coincidencia. */
  "Ͱ"              { return token(sym.ASIGNACION); }
  "++"             { return token(sym.INCREMENTO); }
  "--"             { return token(sym.DECREMENTO); }
  "+"              { return token(sym.SUMA); }
  "-"              { return token(sym.RESTA); }
  "*"              { return token(sym.MULTIPLICACION); }
  "//"             { return token(sym.DIVISION_ENTERA); }
  "/"              { return token(sym.DIVISION); }

  "<="             { return token(sym.MENOR_IGUAL); }
  "<"              { return token(sym.MENOR); }
  ">="             { return token(sym.MAYOR_IGUAL); }
  ">"              { return token(sym.MAYOR); }
  "=="             { return token(sym.IGUAL); }
  "!="             { return token(sym.DIFERENTE); }

  "λ"              { return token(sym.AND); }
  "θ"              { return token(sym.OR); }
  "Σ"              { return token(sym.NOT); }

  /* Delimitadores y separadores reconocidos por la especificación del lenguaje. */
  "¿"              { return token(sym.BLOQUE_ABRE); }
  "?"              { return token(sym.BLOQUE_CIERRA); }
  "є"              { return token(sym.PAREN_ABRE); }
  "э"              { return token(sym.PAREN_CIERRA); }
  "ʃ"              { return token(sym.CORCHETE_ABRE); }
  "ʅ"              { return token(sym.CORCHETE_CIERRA); }
  ","              { return token(sym.COMA); }
  "»"              { return token(sym.FIN_EXPRESION); }

  /*
   * Errores: se registra la causa y se activa PANICO; la entrada inválida no
   * produce terminal. El comentario sin cerrar conserva "¡" como lexema del
   * error y descarta el resto de su línea mediante la recuperación.
   */
  {IdentificadorMalformado} { error("Identificador mal formado", yytext()); }
  {NumeroInvalido}     { error("Número mal formado", yytext()); }
  {CaracterInvalido}   { error("Literal de carácter inválido: debe contener exactamente un carácter", yytext()); }
  {CaracterSinCerrar}  { error("Literal de carácter sin cerrar", yytext()); }
  {CadenaSinCerrar}    { error("Cadena sin cerrar", yytext()); }

  {ComentSinCerrar}    { yypushback(yylength() - 1);
                         error("Comentario de varias líneas sin cerrar", yytext()); }

  /* Cualquier carácter fuera de las reglas anteriores es un error no reconocido. */
  [^]                  { error(String.format("Carácter no reconocido (U+%04X)",
                                             yytext().codePointAt(0)), yytext()); }
}

/*
 * Recuperación tras un error: descarta caracteres hasta el fin de línea y
 * vuelve al estado inicial. Entrada: el resto de la línea actual.
 * Salida: ninguna; la siguiente llamada continúa con la línea posterior.
 */
<PANICO> {
  {FinLinea}       { yybegin(YYINITIAL); }
  [^\r\n]+         { }
}
