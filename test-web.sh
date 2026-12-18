#!/bin/sh
BASE="${BASE:-http://127.0.0.1:8000}"
FAILED=0

# check that the reply text contains what we expect
check_text() {
  name="$1"; url="$2"; expected="$3"
  result=$(curl -s "$url")
  if echo "$result" | grep -q "$expected"; then
    echo "PASS: $name"
  else
    echo "FAIL: $name (got: $result)"
    FAILED=1
  fi
}

# check the status code (200, 400, 404 ...)
check_status() {
  name="$1"; url="$2"; expected="$3"
  status=$(curl -s -o /dev/null -w "%{http_code}" "$url")
  if [ "$status" = "$expected" ]; then
    echo "PASS: $name"
  else
    echo "FAIL: $name (got status $status, wanted $expected)"
    FAILED=1
  fi
}

check_text   "home page loads"      "$BASE/"                              "One-Rep Max Estimator"
check_text   "60 x 12 gives 84.0"   "$BASE/calculate?weight=60&reps=12"   "estimated 1RM: 84.0 kg"
check_text   "100 x 5 gives 116.7"  "$BASE/calculate?weight=100&reps=5"   "estimated 1RM: 116.7 kg"
check_status "80 x 8 returns 200"   "$BASE/calculate?weight=80&reps=8"    200
check_status "abc returns 400"      "$BASE/calculate?weight=abc&reps=5"   400
check_status "weight 0 returns 400" "$BASE/calculate?weight=0&reps=5"     400
check_status "reps 31 returns 400"  "$BASE/calculate?weight=100&reps=31"  400
check_status "unknown page is 404"  "$BASE/nothing"                       404

if [ "$FAILED" -eq 0 ]; then
  echo "All website tests passed"
fi
exit $FAILED