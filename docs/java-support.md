# Java Language Support for Combobulate

This module provides Java language support for Combobulate, enabling structured editing and navigation of Java source code using tree-sitter.

## Features

- **Pretty printing** for Java constructs (classes, methods, fields, etc.)
- **Code templates** for common Java patterns:
  - `m` - main method template
  - `p` - System.out.println statement
  - `f i` - for loop with integer counter
  - `f e` - enhanced for loop (for-each)
  - `i` - if statement
  - `i e` - if-else statement
  - `t` - try-catch block
  - `M` - public method template
  - `F` - private field template
  - `C` - class template
  - `I` - interface template

## Supported Java Constructs

- Class declarations
- Interface declarations
- Method declarations
- Constructor declarations
- Field declarations
- Enum declarations
- All standard Java expressions and statements

## Requirements

- Emacs 29+ with tree-sitter support
- Java tree-sitter grammar installed
- `java-ts-mode` or `java-mode`

## Usage

The Java support is automatically loaded when you open a Java file in a supported mode. Use the standard Combobulate commands for navigation and manipulation:

- `C-c o n` - Navigate to next sibling
- `C-c o p` - Navigate to previous sibling
- `C-c o u` - Navigate up to parent
- `C-c o d` - Navigate down to child
- `C-c o k` - Kill node
- `C-c o c` - Clone node
- `C-c o t` - Transpose nodes

## Templates

Access code templates using the envelope system. Templates are context-aware and will insert appropriate code based on your cursor position.

Example: Position cursor inside a class body and use the main method template (`m`) to quickly insert a main method.
