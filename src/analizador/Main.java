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

/** Lee un archivo fuente y escribe sus tokens y errores léxicos en archivos. */
public class Main {

    private static final String FORMATO = "%-18s %-30s %6s %8s%n";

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

    /** Algunos editores de Windows agregan una marca invisible (BOM) al inicio. */
    private static void saltarBom(BufferedReader lector) throws IOException {
        lector.mark(1);
        if (lector.read() != '\uFEFF') {
            lector.reset();
        }
    }
}
