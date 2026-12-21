/*
 * Analizador léxico del lenguaje imperativo del Anexo I.
 * JFlex genera la clase Lexer; los tipos de token vienen de sym.java (CUP).
 */
package analizador;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java_cup.runtime.Symbol;

%%

%public
%class Lexer
%unicode
%line
%column
%cup

%{
    private final List<ErrorLexico> errores = new ArrayList<>();

    public List<ErrorLexico> getErrores() {
        return Collections.unmodifiableList(errores);
    }

    /* Symbol(tipo, línea, columna, lexema). JFlex cuenta desde 0. */
    private Symbol token(int tipo) {
        return new Symbol(tipo, yyline + 1, yycolumn + 1, yytext());
    }

    /* Modo pánico: registra el error y descarta el resto de la línea. */
    private void error(String descripcion, String lexema) {
        errores.add(new ErrorLexico(descripcion, lexema, yyline + 1, yycolumn + 1));
        yybegin(PANICO);
    }
%}

/* Estado exclusivo: dentro de él solo aplican sus propias reglas */
%x PANICO

/* ---------- Definiciones regulares ---------- */
FinLinea       = \r\n | \r | \n
Espacio        = [ \t\f\r\n]+

Letra          = [a-zA-Z]
Digito         = [0-9]
Identificador  = ({Letra} | "_") ({Letra} | {Digito} | "_")*

LitEntero      = {Digito}+
LitFlotante    = {Digito}+ "." {Digito}+
LitCaracter    = "'" [^'\r\n] "'"
LitCadena      = \" [^\"\r\n]* \"

ComentLinea    = "|" [^\r\n]*
ComentBloque   = "¡" [^!]* "!"

/* Lexemas mal formados */
NumeroInvalido     = {Digito} ({Letra} | {Digito} | "_" | ".")*
CaracterInvalido   = "'" [^'\r\n]* "'"
CaracterSinCerrar  = "'" [^'\r\n]*
CadenaSinCerrar    = \" [^\"\r\n]*
ComentSinCerrar    = "¡" [^!]*

%%

<YYINITIAL> {

  /* ---------- Se ignoran ---------- */
  {Espacio}        { }
  {ComentLinea}    { }
  {ComentBloque}   { }

  /* ---------- Palabras reservadas (antes que Identificador) ---------- */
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

  /* ---------- Literales ---------- */
  "true"           { return token(sym.LIT_TRUE); }
  "false"          { return token(sym.LIT_FALSE); }
  {LitEntero}      { return token(sym.LIT_ENTERO); }
  {LitFlotante}    { return token(sym.LIT_FLOTANTE); }
  {LitCaracter}    { return token(sym.LIT_CARACTER); }
  {LitCadena}      { return token(sym.LIT_CADENA); }

  {Identificador}  { return token(sym.IDENTIFICADOR); }

  /* ---------- Operadores (gana siempre el lexema más largo) ---------- */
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

  /* ---------- Delimitadores ---------- */
  "¿"              { return token(sym.BLOQUE_ABRE); }
  "?"              { return token(sym.BLOQUE_CIERRA); }
  "є"              { return token(sym.PAREN_ABRE); }
  "э"              { return token(sym.PAREN_CIERRA); }
  "ʃ"              { return token(sym.CORCHETE_ABRE); }
  "ʅ"              { return token(sym.CORCHETE_CIERRA); }
  ","              { return token(sym.COMA); }
  "»"              { return token(sym.FIN_EXPRESION); }

  /* ---------- Errores léxicos ---------- */
  {NumeroInvalido}     { error("Número mal formado", yytext()); }
  {CaracterInvalido}   { error("Literal de carácter inválido: debe contener exactamente un carácter", yytext()); }
  {CaracterSinCerrar}  { error("Literal de carácter sin cerrar", yytext()); }
  {CadenaSinCerrar}    { error("Cadena sin cerrar", yytext()); }

  /* Este patrón llega hasta el final del archivo. Se devuelve todo menos
     el "¡" para descartar solo esta línea y seguir con la siguiente. */
  {ComentSinCerrar}    { yypushback(yylength() - 1);
                         error("Comentario de varias líneas sin cerrar", yytext()); }

  [^]                  { error(String.format("Carácter no reconocido (U+%04X)",
                                             yytext().codePointAt(0)), yytext()); }
}

<PANICO> {
  {FinLinea}       { yybegin(YYINITIAL); }
  [^\r\n]+         { }
}
