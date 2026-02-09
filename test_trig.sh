#!/bin/bash
# test_trig.sh

echo "Testing Sin(30)"
# Input: 15 (Sin) -> 30 (Deg) -> 0 (Exit)
echo -e "15\n30\n0" | ./main.exe | grep "Result"

echo "Testing Cos(60)"
# Input: 16 (Cos) -> 60 (Deg) -> 0 (Exit)
echo -e "16\n60\n0" | ./main.exe | grep "Result"

echo "Testing Tan(45)"
# Input: 17 (Tan) -> 45 (Deg) -> 0 (Exit)
echo -e "17\n45\n0" | ./main.exe | grep "Result"
