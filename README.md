# 🧮 x86-64 Scientific Calculator (Assembly + Python)

This project is a high-performance scientific calculator powered by an **x86-64 Assembly backend** and a modern **Streamlit (Python) frontend**. It runs on Linux (or WSL on Windows).

## Prerequisites

Before running, ensure you have the following installed in your Linux/WSL environment:

1.  **NASM** (Netwide Assembler): For compiling assembly code.
    ```bash
    sudo apt update
    sudo apt install nasm
    ```
2.  **GCC / LD**: For linking object files (usually pre-installed).
    ```bash
    sudo apt install build-essential
    ```
3.  **Python 3 & PIP**: For the frontend.
    ```bash
    sudo apt install python3 python3-pip
    ```
4.  **Streamlit**: Python library for the UI.
    ```bash
    pip install streamlit
    ```

## Installation

1.  **Extract the Project**:
    Download and extract the project folder (e.g., `scientific_calculator`).
    
2.  **Navigate to the Directory**:
    Open your terminal (WSL) and go to the folder:
    ```bash
    cd /path/to/scientific_calculator
    ```

## How to Run

### Step 1: Build the Assembly Backend
You must compile the assembly code first. Run the build script:

```bash
./build.sh
```

*If you get a "permission denied" error, run `chmod +x build.sh` first.*

This will create a `main.exe` executable.

### Step 2: Start the Application
Run the Python frontend using Streamlit:

```bash
streamlit run app.py
```

This will launch a local web server (usually at `http://localhost:8501`) and open it in your browser.

## Features

-   **Standard Math**: Addition, Subtraction, Multiplication, Division, Modulo.
-   **Scientific Functions**: Power, Factorial, Square Root, Logarithms (Log10, Log2, Ln), Exp.
-   **Expression Mode**: Type complex equations like `2+3*4^2`.
-   **Accumulator (Continue)**: Use previous results in new calculations.
-   **High Performance**: Core logic runs in native assembly for speed.

## Troubleshooting

-   **"Executable not found"**: Ensure you ran `./build.sh`.
-   **"Exec format error" (Windows)**: You must run this inside **WSL (Ubuntu)**, not standard Windows Command Prompt.
