#!/bin/sh
# Uso: ./ejecutar.sh ejemplos/valido.txt
java -Dfile.encoding=UTF-8 -cp "$(dirname "$0")/bin:$(dirname "$0")/lib/java-cup-11b-runtime.jar" analizador.Main "$@"
