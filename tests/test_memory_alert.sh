#!/bin/bash

# Simple test script for memory alerts

echo "--- Starting Memory Alert Test ---"

# 1. Temporarily set the memory threshold to a very low value (10%)
# This should always trigger an alert.
echo "MEMORY_USAGE_THRESHOLD=10" > ../config/thresholds.conf
echo "CPU_USAGE_THRESHOLD=90" >> ../config/thresholds.conf
echo "DISK_SPACE_THRESHOLD=95" >> ../config/thresholds.conf

echo "Test setup: Memory threshold set to 10%."

# 2. Run the main script
# We redirect output to /dev/null to keep the test log clean.
../main.sh > /dev/null 2>&1

# 3. Check the log file for the expected CRITICAL alert
if grep -q "CRITICAL: High Memory Usage detected" ../logs/sysmonitor.log; then
    echo "✅ SUCCESS: Critical memory alert was correctly logged."
    exit 0
else
    echo "❌ FAILED: The script did not log a critical memory alert."
    exit 1
fi