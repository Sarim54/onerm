#!/bin/sh

#Tests where the program should print an answer

# Test 1: 60 kg for 12 reps -> 84.0
result=$(docker run --rm onerm:1.0 60 12)
if [ "$result" = "60 kg x 12 reps -> estimated 1RM: 84.0 kg" ]; then
  echo "PASS: 60 12"
else
  echo "FAIL: 60 12"
  exit 1
fi

# Test 2: 100 kg for 5 reps -> 116.7
result=$(docker run --rm onerm:1.0 100 5)
if [ "$result" = "100 kg x 5 reps -> estimated 1RM: 116.7 kg" ]; then
  echo "PASS: 100 5"
else
  echo "FAIL: 100 5"
  exit 1
fi

# Test 3: 1 rep is already your max -> 100.0
result=$(docker run --rm onerm:1.0 100 1)
if [ "$result" = "100 kg x 1 reps -> estimated 1RM: 100.0 kg" ]; then
  echo "PASS: 100 1"
else
  echo "FAIL: 100 1"
  exit 1
fi

# Test 4: 50 kg for 30 reps -> 100.0
result=$(docker run --rm onerm:1.0 50 30)
if [ "$result" = "50 kg x 30 reps -> estimated 1RM: 100.0 kg" ]; then
  echo "PASS: 50 30"
else
  echo "FAIL: 50 30"
  exit 1
fi

# Tests where the program should refuse (exit code)

# Test 5: "abc" is not a number -> code 1
docker run --rm onerm:1.0 abc 5 > /dev/null 2>&1
if [ $? -eq 1 ]; then
  echo "PASS: abc 5"
else
  echo "FAIL: abc 5"
  exit 1
fi

# Test 6: weight of 0 makes no sense -> code 2
docker run --rm onerm:1.0 0 5 > /dev/null 2>&1
if [ $? -eq 2 ]; then
  echo "PASS: 0 5"
else
  echo "FAIL: 0 5"
  exit 1
fi

# Test 7: 2.5 reps is not a whole number -> code 2
docker run --rm onerm:1.0 100 2.5 > /dev/null 2>&1
if [ $? -eq 2 ]; then
  echo "PASS: 100 2.5"
else
  echo "FAIL: 100 2.5"
  exit 1
fi

# Test 8: 31 reps is above the limit of 30 -> code 2
docker run --rm onerm:1.0 100 31 > /dev/null 2>&1
if [ $? -eq 2 ]; then
  echo "PASS: 100 31"
else
  echo "FAIL: 100 31"
  exit 1
fi

echo "All tests passed"