# LFAC Homework - Language Parser and Interpreter

A language parser and interpreter for the CS++ programming language, developed as an academic project for the Formal Languages and Compiler Automata (LFAC) course.

## 📋 About

This repository contains an implementation of a **parser and interpreter** for the CS++ language (an educational programming language based on C++). The project performs lexical and syntactic analysis, builds an Abstract Syntax Tree (AST), and manages a symbol table for type checking and scope validation.

**Note:** This is an interpreter/parser, not a full compiler - it doesn't generate machine code or bytecode, but rather analyzes and executes the code directly.

## 🏗️ Project Structure

```
LFAC-homework/
├── CS++/
│   ├── src/                  # Source code
│   │   ├── parser.l          # Lexical analyzer (Flex)
│   │   ├── parser.y          # Syntax analyzer (Bison)
│   │   ├── AST.cpp/AST.h     # Abstract Syntax Tree implementation
│   │   ├── SymTable.cpp/SymTable.h  # Symbol table
│   │   ├── DataInfo.h        # Data structures
│   │   └── Value.h           # Value management
│   ├── target/               # Build output
│   └── makefile              # Build configuration
├── code example.txt          # CS++ code examples
└── exemplu                   # Test files
```

## 🚀 Features

### Main Components

1. **Lexical Analyzer (Lexer)** - `parser.l`
   - Tokenization and lexical pattern recognition
   - Identification of keywords, identifiers, operators, and literals

2. **Syntax Analyzer (Parser)** - `parser.y`
   - Context-free grammar-based parsing
   - AST construction during parsing
   - Syntax error handling

3. **Abstract Syntax Tree (AST)** - `AST.cpp/AST.h`
   - Hierarchical representation of program structure
   - Expression traversal and evaluation
   - Support for different node types (expressions, statements, declarations)

4. **Symbol Table** - `SymTable.cpp/SymTable.h`
   - Scope and variable declaration management
   - Type checking and compatibility validation
   - Detection of redeclarations and uninitialized variables

## 🛠️ Technologies

- **Language**: C++
- **Flex**: Lexical analyzer generator
- **Bison**: LALR parser generator
- **Make**: Build automation

## 📦 Installation & Build

### Prerequisites

```bash
# Ubuntu/Debian
sudo apt-get install flex bison g++ make

# macOS
brew install flex bison gcc make
```

### Build

```bash
cd CS++
make
```

This will generate the executable in the `target/` directory.

## 💻 Usage

```bash
# Run the parser on an example file
./target/parser < ../code\ example.txt

# Or
./target/parser < ../exemplu
```


**Code Example:**
See `code example.txt` for detailed syntax examples.

## 🎓 Academic Context

This project was developed for the **Formal Languages and Compiler Automata** course and demonstrates:
- Design and implementation of a language parser/interpreter
- Practical application of formal language theory
- Use of industry-standard tools (Flex, Bison)
- Memory management and complex data structures in C++


*Project completed for LFAC - 2025/2026*
