package analizador;

/** Error léxico con su ubicación en el archivo fuente. */
public class ErrorLexico {
    private final String descripcion;
    private final String lexema;
    private final int linea;
    private final int columna;

    public ErrorLexico(String descripcion, String lexema, int linea, int columna) {
        this.descripcion = descripcion;
        this.lexema = lexema;
        this.linea = linea;
        this.columna = columna;
    }

    @Override
    public String toString() {
        return String.format("Línea %d, columna %d: %s -> %s", linea, columna, descripcion, lexema);
    }
}
