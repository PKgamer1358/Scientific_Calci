#!/bin/bash
# Assemble modules
nasm -f elf64 io.asm -o io.o
nasm -f elf64 math_ops.asm -o math_ops.o
nasm -f elf64 expression.asm -o expression.o
nasm -f elf64 main.asm -o main.o

# Link executables
ld main.o io.o math_ops.o expression.o -o main.exe

# Run test
echo "Build complete. Run with ./main.exe"
