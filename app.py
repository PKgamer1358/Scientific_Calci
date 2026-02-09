import streamlit as st
import subprocess
import os

# -------------------------------------------------
# Session State Initialization
# -------------------------------------------------
if 'accumulator' not in st.session_state:
    st.session_state.accumulator = None
if 'last_result' not in st.session_state:
    st.session_state.last_result = None

# -------------------------------------------------
# Streamlit Page Config
# -------------------------------------------------
st.set_page_config(
    page_title="Scientific Calculator",
    page_icon="🧮",
    layout="centered"
)

st.title("🧮 Calculator Dashboard")
st.caption("Assembly-powered computation engine (x86-64)")

if st.session_state.last_result:
    st.metric("Accumulator (ANS)", st.session_state.last_result)

st.divider()

# -------------------------------------------------
# Operation Selection
# -------------------------------------------------
operation_map = {
    "Addition": "1",
    "Subtraction": "2",
    "Multiplication": "3",
    "Division": "4",
    "Modulo": "5",
    "Power (x^y)": "6",
    "Factorial": "7",
    "Square Root": "8",
    "Log10": "9",
    "Exp (e^x)": "10",
    "Cube Root": "11",
    "Ln (Natural Log)": "12",
    "Log2": "13",
    "Expression Mode": "14"
}

# Layout: Operation Select + Accumulator Toggle
col1, col2 = st.columns([2, 1])

with col1:
    operation = st.selectbox(
        "Select Operation",
        list(operation_map.keys())
    )

with col2:
    st.write("") # Spacer
    st.write("")
    use_acc = st.checkbox("Continue with Result", value=False, disabled=(st.session_state.last_result is None))
    
    # Force disable if memory is empty (Fix for persistent checked state after reset)
    if st.session_state.last_result is None:
        use_acc = False

# -------------------------------------------------
# Accumulator Display & Logic
# -------------------------------------------------
input1 = None
input2 = None
expression = None

# If Continue Mode is ON, Input 1 is fixed to Last Result
if use_acc and st.session_state.last_result is not None:
    st.info(f"Using Previous Result: **{st.session_state.last_result}**")
    try:
        input1 = int(st.session_state.last_result)
    except:
        st.warning("Last result invalid for continuation.")
        use_acc = False

# Group Operations by Input Type
two_inputs = ["Addition", "Subtraction", "Multiplication", "Division", "Modulo", "Power (x^y)"]
one_input = [
    "Factorial", "Square Root", "Log10", "Exp (e^x)", "Cube Root", 
    "Ln (Natural Log)", "Log2"
]
expression_input = ["Expression Mode"]

if operation in two_inputs:
    if not use_acc:
        input1 = st.number_input("Enter first number", key="num1", step=1, format="%d")
    
    input2 = st.number_input("Enter second number", key="num2", step=1, format="%d")

elif operation in one_input:
    label = "Enter number"
    if "Base" in operation: label = "Enter Base"
    if "Base" in operation: label = "Enter Base"
    
    if not use_acc:
        input1 = st.number_input(label, key="num1", step=1, format="%d")
    # If use_acc is True, input1 is already set above

elif operation in expression_input:
    if use_acc:
        def_val = f"{st.session_state.last_result}"
        expression = st.text_input("Enter Expression", value=def_val, key="expr_acc", max_chars=250)
    else:
        expression = st.text_input("Enter Expression (e.g. 2+3*4)", key="expr", max_chars=250)

# Clear Accumulator Button
if st.button("Clear Memory / Reset"):
    st.session_state.clear()
    st.rerun()

# -------------------------------------------------
# Calculate Button
# -------------------------------------------------
import re
if st.button("Calculate"):
    # Validation
    if operation in expression_input:
        if not expression:
            st.error("Please enter an expression.")
            st.stop()
        if not re.match(r'^[0-9+\-*/%^ ]+$', expression):
            if '.' in expression:
                st.error("Invalid input! Decimal numbers are not supported (Integers only).")
            else:
                st.error("Invalid input! Only numbers and operators (+, -, *, /, %, ^) are allowed.")
            st.stop()

    # Prepare Input String
    op_code = operation_map[operation]
    input_data = f"{op_code}\n"

    if operation in two_inputs:
        input_data += f"{input1}\n{input2}\n"
    elif operation in one_input:
        input_data += f"{input1}\n"
    elif operation in expression_input:
        input_data += f"{expression}\n"
    
    # Append Exit code to prevent infinite loop if executable loops
    input_data += "0\n"

    # -------------------------------------------------
    # Expression Mode: Auto-Prefix with ANS if needed
    # -------------------------------------------------
    if operation in expression_input and use_acc and st.session_state.last_result:
        # Check if expression starts with an operator
        clean_expr = expression.strip()
        if clean_expr and clean_expr[0] in ['+', '-', '*', '/', '%', '^']:
             # Modify input_data to inject ANS before the operator
             # Current input_data end is: "14\n{expression}\n0\n"
             # We need to change {expression} to {ANS}{expression}
             # But we already constructed input_data. Let's reconstruct or patch it.
             # Easier: Reconstruction
             input_data = f"{op_code}\n{st.session_state.last_result}{expression}\n0\n"
             st.info(f"Auto-prefixed ANS: {st.session_state.last_result}{expression}")

    # -------------------------------------------------
    # Execute Assembly
    # -------------------------------------------------
    # -------------------------------------------------
    # Execute Assembly (For Non-Memory Ops)
    # -------------------------------------------------
    executable = "./main.exe"
    if not os.path.exists(executable):
        executable = "./main" # Fallback for Linux naming if .exe not used
    
    if not os.path.exists(executable):
         st.error(f"Executable not found: {executable}")
         st.stop()

    try:
        result_found = False
        process = subprocess.Popen(
            [executable],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True
        )

        # -------------------------------------------------
        # Send Input Line-by-Line with Delay
        # -------------------------------------------------
        # The assembly program reads a chunk (256 bytes). If we send all inputs at once,
        # the first read might consume everything, but only process the first item.
        # The subsequent reads will then hang on an empty pipe.
        # SOLUTION: Send inputs slowly to ensure separate reads.
        
        import time
        
        if operation in expression_input and not input_data.strip():
             st.warning("Please enter an expression.")
             st.stop()
        
        lines_to_send = input_data.strip().split('\n')
        
        for line in lines_to_send:
            if process.poll() is not None:
                break # Process exited early
            
            process.stdin.write(line + "\n")
            process.stdin.flush()
            time.sleep(0.05) # Small delay to let assembly read process
            
        output, error = process.communicate(timeout=2)
        
        if process.returncode != 0:
            st.error(f"Assembly process exited with error code {process.returncode}")
            if error: st.code(error)
            
        lines = output.splitlines()
        for line in lines:
            if "Result:" in line:
                # Extract just the number after "Result:"
                try:
                    parts = line.split("Result:")
                    if len(parts) > 1:
                        result_val = parts[1].strip()
                        st.success("✅ Calculation Successful")
                        st.metric(label="Result", value=result_val)
                        
                        # UPDATE SESSION STATE WITH RESULT
                        st.session_state.last_result = result_val
                        result_found = True
                        break # Prevent accidental overwrite by subsequent lines

                    else:
                        st.code(line.strip())
                except:
                    st.code(line.strip())
            elif "Memory Value:" in line:
                 st.success("Variable Recalled")
                 st.code(line.strip())
                 result_found = True
            elif "Error:" in line or "overflow" in line.lower():
                 # Clean up error message by removing prompts
                 err_msg = line.strip()
                 if "Error:" in err_msg:
                     try:
                         parts = err_msg.split("Error:")
                         if len(parts) > 1:
                             # Reconstruct full error message safely
                             err_msg = "Error:" + parts[-1]
                     except:
                         pass
                 st.error(err_msg)
                 result_found = True
        
        if not result_found:
             # Fallback: maybe just show output
            st.warning("Calculation finished, result line not detected.")
            with st.expander("Full Output"):
                st.code(output)

    except subprocess.TimeoutExpired:
        process.kill()
        st.error("Timeout: Assembly program did not respond.")
    except Exception as e:
        st.error(f"System Error: {e}")

st.divider()
#st.markdown("""
#### 📝 Notes & Limitations
#*   **Expression Mode**: Supports `+`, `-`, `*`, `/`, `%` (Modulo), `^` (Power).
#*   **Unary Minus**: Supported (e.g., `-5+3`).
#*   **Parentheses**: Not supported in this version.
#*   **Input**: Integers only.
#""")
