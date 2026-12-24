package analizador;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintStream;
import java.io.PrintWriter;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java_cup.runtime.Symbol;

/**
 * Punto de entrada del analizador léxico.
 *
 * <p>Entrada: una ruta de archivo fuente y, opcionalmente, una carpeta de salida,
 * recibidas como argumentos de línea de comandos. El fuente debe estar codificado
 * en UTF-8. Salida: archivos de tokens y errores léxicos en la carpeta indicada
 * (o en {@code salida}), además de un resumen en consola. No realiza análisis
 * sintáctico.</p>
 */
public class Main {

    /** Anchos de columna para las tablas de tokens generadas. */
    private static final String FORMATO = "%-18s %-30s %6s %8s%n";

    /**
     * Valida los argumentos, configura la salida de consola y ejecuta el análisis.
     *
     * <p>Restricciones: se acepta uno o dos argumentos; el fuente debe ser UTF-8.</p>
     *
     * @param args ruta del fuente y, opcionalmente, ruta de la carpeta de salida
     * @throws IOException si ocurre un error de lectura o escritura
     */
    public static void main(String[] args) throws IOException {
        // Para que la consola muestre bien las tildes y los símbolos del lenguaje
        System.setOut(new PrintStream(System.out, true, "UTF-8"));
        System.setErr(new PrintStream(System.err, true, "UTF-8"));
        if (args.length < 1 || args.length > 2) {
            System.err.println("Uso: Main <archivo fuente> [carpeta de salida]");
            System.exit(2);
        }
        Path fuente = Paths.get(args[0]);
        Path carpeta = Paths.get(args.length == 2 ? args[1] : "salida");
        try {
            analizar(fuente, carpeta);
        } catch (CharacterCodingException e) {
            System.err.println("El archivo no está guardado en UTF-8: " + fuente);
            System.exit(1);
        } catch (IOException e) {
            System.err.println("No se pudo leer o escribir: " + e.getMessage());
            System.exit(1);
        }
    }

    /**
     * Coordina la lectura del fuente, el análisis con JFlex y la creación de informes.
     *
     * <p>Restricciones: interpreta el archivo como UTF-8 y crea el directorio si falta.</p>
     *
     * @param fuente ruta del archivo que se analizará
     * @param carpeta directorio donde se escribirán los informes
     * @throws IOException si no se puede abrir el fuente o escribir los informes
     */
    private static void analizar(Path fuente, Path carpeta) throws IOException {
        try (BufferedReader lector = Files.newBufferedReader(fuente, StandardCharsets.UTF_8)) {
            saltarBom(lector);
            Files.createDirectories(carpeta);
            String nombre = fuente.getFileName().toString();
            Path archivoTokens = carpeta.resolve(nombre + ".tokens.txt");
            Path archivoErrores = carpeta.resolve(nombre + ".errores.txt");

            Lexer lexer = new Lexer(lector);
            int cantidad = escribirTokens(lexer, archivoTokens);
            escribirErrores(lexer, archivoErrores);

            System.out.println("Tokens encontrados: " + cantidad + " -> " + archivoTokens);
            System.out.println("Errores léxicos: " + lexer.getErrores().size() + " -> " + archivoErrores);
            for (ErrorLexico error : lexer.getErrores()) {
                System.out.println("  " + error);
            }
        }
    }

    /**
     * Consume todos los tokens y escribe su tipo, lexema y posición de origen.
     *
     * <p>Restricciones: el formato de posición usa líneas y columnas desde 1.</p>
     *
     * @param lexer analizador que produce los símbolos del fuente
     * @param destino archivo UTF-8 en el que se guardará la tabla
     * @return cantidad de tokens escritos, sin contar EOF
     * @throws IOException si no se puede escribir el archivo
     */
    private static int escribirTokens(Lexer lexer, Path destino) throws IOException {
        int cantidad = 0;
        try (PrintWriter salida = new PrintWriter(Files.newBufferedWriter(destino, StandardCharsets.UTF_8))) {
            salida.printf(FORMATO, "TIPO", "LEXEMA", "LÍNEA", "COLUMNA");
            Symbol token = lexer.next_token();
            while (token.sym != sym.EOF) {
                // En Symbol, left guarda la línea y right la columna (ver Lexer.flex)
                salida.printf(FORMATO, sym.terminalNames[token.sym], token.value, token.left, token.right);
                cantidad++;
                token = lexer.next_token();
            }
        }
        return cantidad;
    }

    /**
     * Escribe los errores léxicos detectados, o un mensaje si no hubo errores.
     *
     * <p>Restricciones: no modifica ni limpia los errores almacenados en el lexer.</p>
     *
     * @param lexer analizador que mantiene la lista de errores encontrados
     * @param destino archivo UTF-8 en el que se guardará el informe
     * @throws IOException si no se puede escribir el archivo
     */
    private static void escribirErrores(Lexer lexer, Path destino) throws IOException {
        try (PrintWriter salida = new PrintWriter(Files.newBufferedWriter(destino, StandardCharsets.UTF_8))) {
            if (lexer.getErrores().isEmpty()) {
                salida.println("Sin errores léxicos.");
            }
            for (ErrorLexico error : lexer.getErrores()) {
                salida.println(error);
            }
        }
    }

    /**
     * Descarta una marca BOM UTF-8 si aparece al principio del flujo.
     *
     * <p>Restricciones: solo inspecciona el primer carácter; conserva la lectura si no es BOM.</p>
     *
     * @param lector flujo de caracteres ya abierto
     * @throws IOException si ocurre un error al marcar, leer o restablecer el flujo
     */
    private static void saltarBom(BufferedReader lector) throws IOException {
        lector.mark(1);
        if (lector.read() != '\uFEFF') {
            lector.reset();
        }
    }
}
