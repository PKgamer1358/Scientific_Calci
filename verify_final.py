
import subprocess
import time

def run_test(expression, expected_output, description):
    print(f"Testing: {description} -> '{expression}'")
    try:
        # Construct input: Select Expression Mode (14) -> Enter Expresion -> Exit (0)
        input_str = f"14\n{expression}\n0\n"
        
        process = subprocess.Popen(
            ["./main.exe"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True
        )
        
        stdout, stderr = process.communicate(input=input_str, timeout=2)
        
        # Check if expected output is in stdout
        output_clean = stdout.replace('\r', '').replace('\n', ' ')
        
        if expected_output in stdout:
            print(f"PASS: Got '{expected_output}'")
            return True
        else:
            print(f"FAIL: Expected '{expected_output}'")
            print(f"   Full Output: \n{stdout}")  # Show FULL output
            return False
            
    except Exception as e:
        print(f"ERROR: {e}")
        return False

def main():
    print("===== CALCULATOR EDGE CASE VERIFICATION =====")
    
    tests = [
        # --- OPERATOR PRECEDENCE ---
        ("2+3*4", "Result: 14", "Mult before Add"),
        ("10-6/3", "Result: 8", "Div before Sub"),
        ("4*3+2", "Result: 14", "Left-to-right mixing"),
        ("8/4*2", "Result: 4", "Left associative Div/Mult"),
        ("4*2^3", "Result: 32", "Power before Mult"),
        ("2^3^2", "Result: 512", "Right associative Power"),

        # --- UNARY MINUS CASES ---
        ("-5+3", "Result: -2", "Unary at start"),
        ("4*-2", "Result: -8", "Unary after operator"),
        ("-2^2", "Result: -4", "Unary after Power (binding check)"),
        ("-6+4*7^2/7", "Result: 22", "Complex Expression"),
        ("--5", "Error: Invalid input", "Multiple unary ops (Invalid)"),
        ("-5*-2", "Result: 10", "Unary * Unary"),

        # --- DIVISION & MODULO ERRORS ---
        ("10/0", "Error: Division by zero!", "Div by Zero"),
        ("10%0", "Error: Division by zero!", "Mod by Zero"),
        ("0/5", "Result: 0", "Zero numerator"),
        ("5%3", "Result: 2", "Modulo"),
        ("-5%3", "Result: -2", "Negative Modulo"),

        # --- POWER FUNCTION EDGE CASES ---
        ("2^0", "Result: 1", "Power 0"),
        ("0^5", "Result: 0", "Base 0"),
        ("0^0", "Result: 1", "0^0 case"),
        ("2^-2", "Result: 0", "Negative exponent (int math)"),
        ("10^10", "Error: Overflow!", "Overflow"),

        # --- INTEGER OVERFLOW CASES ---
        ("9223372036854775807+1", "Error: Overflow!", "Max Int+1"),
        ("3037000500*3037000500", "Error: Overflow!", "Large Mult"),
        ("2^63", "Error: Overflow!", "Power Overflow"),

        # --- SYNTAX / INPUT VALIDATION ---
        ("+5", "Error: Invalid input", "Leading Plus (Invalid)"),
        ("5+", "Error: Invalid input", "Trailing Operator"),
        ("5++2", "Error: Invalid input", "Double Operator"),
        ("**", "Error: Invalid input", "Double Star"),
        ("2^^3", "Error: Invalid input", "Double Caret"),
        ("5 5", "Error: Invalid input", "Space Separation"),
        ("abc+1", "Error: Invalid input", "Alphabetic"),

        # --- WHITESPACE HANDLING ---
        (" 2 + 3 * 4", "Result: 14", "Leading Space"),
        ("- 5 + 2", "Result: -3", "Space in Unary"),
        ("4 * - 2", "Result: -8", "Space in Binary/Unary"),

        # --- BOUNDARY / EMPTY INPUT ---
        ("", "Error: Invalid input", "Empty Input"),
        ("0", "Result: 0", "Zero"),
        ("-0", "Result: 0", "Negative Zero"),
        ("0005+02", "Result: 7", "Leading Zeros")
    ]
    
    passed = 0
    total = len(tests)
    
    for expr, expect, desc in tests:
        if run_test(expr, expect, desc):
            passed += 1
        print("-" * 40)
        
    print(f"\nSummary: {passed}/{total} Tests Passed")

if __name__ == "__main__":
    main()
