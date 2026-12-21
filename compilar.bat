@echo off
rem Genera Lexer.java, Parser.java y sym.java, y compila todo en bin\
cd /d "%~dp0"
java -Dfile.encoding=UTF-8 -jar lib\jflex-full-1.9.1.jar --encoding UTF-8 --nobak -d src\analizador src\Lexer.flex || exit /b 1
java -Dfile.encoding=UTF-8 -jar lib\java-cup-11b.jar -destdir src\analizador -parser Parser -symbols sym src\Parser.cup || exit /b 1
if not exist bin mkdir bin
javac -encoding UTF-8 -cp lib\java-cup-11b-runtime.jar -d bin src\analizador\*.java
