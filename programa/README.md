# Analizador léxico

Scanner para el lenguaje del Anexo I, hecho con JFlex (`%cup`). Los tokens son `Symbol` y sus tipos salen de la clase `sym` que genera CUP.

## Requisitos

- JDK 11 o superior (probado con JDK 21).
- Las librerías ya están en `lib/`:

| Archivo | Uso |
|---|---|
| `jflex-full-1.9.1.jar` | genera `Lexer.java` |
| `java-cup-11b.jar` | genera `sym.java` y `Parser.java` |
| `java-cup-11b-runtime.jar` | clase `Symbol`; se necesita para compilar y ejecutar |

## Compilar y ejecutar

| Paso | Linux o macOS | Windows |
|---|---|---|
| Generar y compilar | `./compilar.sh` | `compilar.bat` |
| Ejecutar | `./ejecutar.sh ejemplos/valido.txt` | `ejecutar.bat ejemplos\valido.txt` |

El archivo fuente debe estar guardado en UTF-8. Los resultados quedan en `salida/`:

- `<fuente>.tokens.txt`: tipo, lexema, línea y columna de cada token.
- `<fuente>.errores.txt`: errores léxicos. También se muestran en consola.

Línea y columna empiezan en 1.

## Archivos

- `src/Lexer.flex`: definiciones regulares, reglas y manejo de errores.
- `src/Parser.cup`: terminales y una gramática mínima, porque CUP exige al menos una producción.
- `src/analizador/Main.java`: lee el fuente y escribe los resultados.
- `src/analizador/ErrorLexico.java`: datos de un error.
- `src/analizador/Lexer.java`, `Parser.java`, `sym.java`: generados; no se editan a mano.

## Manejo de errores

Se usa recuperación en modo pánico: se registra el error, se descarta el resto de la línea y el análisis sigue en la siguiente. Por eso se reporta como máximo un error por línea. Los tokens reconocidos antes del error se conservan.

Se detectan caracteres no reconocidos, identificadores mal formados que comienzan con dígitos y continúan con letras o `_` (por ejemplo, `2b`), números mal formados (`01`, `3.`, `1.2.3`), literales de carácter inválidos o sin cerrar, cadenas sin cerrar y comentarios de varias líneas sin cerrar.

## Decisiones de diseño

El Anexo I no fija la escritura de estos elementos, así que se eligió:

- Tipos: `int`, `float`, `bool`, `char`, `string`.
- Booleanos: `true`, `false`.
- Relacionales: `<`, `<=`, `>`, `>=`, `==`, `!=`.
- Ramas del switch: `case` y `default`, sin dos puntos.
- Identificadores: letras sin tilde, dígitos y `_`; no empiezan con dígito.
- Enteros: `0` o un entero decimal distinto de cero sin ceros iniciales, con signo `+` o `-` opcional.
- Flotantes: signo opcional, parte entera (`0` o un entero sin ceros iniciales), punto y uno o más dígitos decimales; por ejemplo, `2.0` y `-1.5`.
- Carácter entre comillas simples y cadena entre comillas dobles, sin secuencias de escape.

Otras consecuencias de las reglas:

- El signo negativo se entrega como token `RESTA`; el parser decidirá si es unario o binario.
- Un comentario `¡ ... !` termina en el primer `!`, por lo que no puede contener ese símbolo.
- Que exista un único `navidad` se validará en las fases siguientes; el scanner solo reconoce la palabra.
