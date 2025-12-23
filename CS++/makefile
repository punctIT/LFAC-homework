
SRC := src
TARGET := target
PROG := parser

YFILE := $(SRC)/$(PROG).y
LFILE := $(SRC)/$(PROG).l
CPPS := $(SRC)/SymTable.cpp $(SRC)/AST.cpp


TAB_C := $(TARGET)/$(PROG).tab.c
TAB_H := $(TARGET)/$(PROG).tab.h
LEX_C := $(TARGET)/lex.yy.c

BIN := $(TARGET)/$(PROG)

all: $(BIN)

$(TARGET):
	mkdir -p $(TARGET) 

$(TAB_C) $(TAB_H): $(YFILE) | $(TARGET)
	bison -d -o $(TAB_C) $(YFILE) -Wcounterexamples

$(LEX_C): $(LFILE) $(TAB_H)
	lex -o $(LEX_C) $(LFILE)

$(BIN): $(CPPS) $(LEX_C) $(TAB_C)
	g++ -I $(SRC) $(CPPS) $(LEX_C) $(TAB_C) -o $(BIN)

clean:
	rm -rf $(TARGET)

.PPHONY: all clean
