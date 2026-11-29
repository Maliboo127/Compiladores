# Compilador SlimC en C++ (front-end: léxico, sintáctico y semántico)
CXX = g++
CXXFLAGS = -std=c++11 -Wall -Wno-unused-function -g

slimc: parser.tab.cpp lex.yy.cpp tabla_simbolos.cpp tabla_simbolos.h
	$(CXX) $(CXXFLAGS) -o slimc parser.tab.cpp lex.yy.cpp tabla_simbolos.cpp

parser.tab.cpp parser.tab.hpp: parser.y
	bison -d -o parser.tab.cpp parser.y

lex.yy.cpp: lexer.l parser.tab.hpp
	flex -o lex.yy.cpp lexer.l

test: slimc
	./slimc correcto.c
	./slimc errores.c

clean:
	rm -f slimc slimc.exe parser.tab.cpp parser.tab.hpp lex.yy.cpp
