import subprocess
import time
import sys

def run_test_debug(inputs):
    print(f"DEBUG: Starting test with inputs: {inputs}")
    cmd = ["wsl", "./main.exe"]
    process = subprocess.Popen(
        cmd,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        bufsize=0 # Unbuffered
    )
    
    stdout_data = []
    
    try:
        # Give it a moment to start
        time.sleep(1)
        
        for inp in inputs:
            if process.poll() is not None:
                print("DEBUG: Process exited early")
                break
            
            print(f"DEBUG: Sending '{inp}'")
            process.stdin.write(inp + "\n")
            process.stdin.flush()
            
            # Read whatever is available
            # Note: This is blocking, but with small inputs it might be okay or just rely on final read
            time.sleep(0.5) 
            
        out, err = process.communicate(timeout=5)
        print(f"DEBUG: Output received ({len(out)} chars)")
        print(f"DEBUG: Stderr received ({len(err)} chars)")
        if err: print(f"STDERR: {err}")
        return out, err
        
    except subprocess.TimeoutExpired:
        process.kill()
        out, err = process.communicate()
        print(f"DEBUG: TIMEOUT. Output so far:\n{out}")
        return out, err
    except Exception as e:
        process.kill()
        print(f"DEBUG: Exception {e}")
        return str(e), ""

print("--- VERIFICATION START ---")

# Test Sin(30) -> 0.5
print("Testing Sin(30)...")
out, err = run_test_debug(["15", "30", "0"])

if "0.500" in out:
    print("PASS: Sin(30) = 0.500")
elif "Result: 500" in out: # Maybe integer print issue?
    print("PARTIAL PASS: Result found but formatting might be off")
    print(out)
else:
    print("FAIL")
    print("FULL OUTPUT:")
    print(out)

print("--- VERIFICATION END ---")
