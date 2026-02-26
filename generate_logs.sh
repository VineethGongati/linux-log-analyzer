#!/bin/bash

# ============================================
#   Fake Apache Log Generator
#   Description: Generates fake Apache-style
#   access log entries for practice
# ============================================

# Fake data arrays
IPS=("192.168.1.1" "10.0.0.5" "203.0.113.5" "198.51.100.2" "172.16.0.10" "45.33.32.156" "8.8.8.8" "103.21.244.0" "185.220.101.5" "66.249.66.1")

PAGES=("/home" "/about" "/contact" "/products" "/login" "/dashboard" "/blog" "/api/data" "/services" "/pricing")

METHODS=("GET" "GET" "GET" "GET" "POST")

STATUSES=("200" "200" "200" "200" "404" "500" "301" "200" "404" "200")

MONTHS=("Jan" "Feb" "Mar")

OUTPUT_FILE="access.log"

# Clear the file if it already exists
> "$OUTPUT_FILE"

echo "Generating 1000 fake log entries..."

for i in $(seq 1 1000); do
    IP=${IPS[$RANDOM % ${#IPS[@]}]}
    PAGE=${PAGES[$RANDOM % ${#PAGES[@]}]}
    METHOD=${METHODS[$RANDOM % ${#METHODS[@]}]}
    STATUS=${STATUSES[$RANDOM % ${#STATUSES[@]}]}
    MONTH=${MONTHS[$RANDOM % ${#MONTHS[@]}]}
    DAY=$((RANDOM % 28 + 1))
    HOUR=$((RANDOM % 24))
    MIN=$((RANDOM % 60))
    SEC=$((RANDOM % 60))
    SIZE=$((RANDOM % 5000 + 100))

    echo "$IP - - [$DAY/$MONTH/2026:$HOUR:$MIN:$SEC +0000] \"$METHOD $PAGE HTTP/1.1\" $STATUS $SIZE" >> "$OUTPUT_FILE"
done

echo "Done! access.log created with 1000 lines."
echo "You can view it by running: head -20 access.log"
