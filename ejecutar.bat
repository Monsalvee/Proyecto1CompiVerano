@echo off
chcp 65001 >nul
rem Uso: ejecutar.bat ejemplos\valido.txt
java -Dfile.encoding=UTF-8 -cp "%~dp0bin;%~dp0lib\java-cup-11b-runtime.jar" analizador.Main %*
