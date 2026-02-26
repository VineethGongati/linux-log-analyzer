#!/bin/bash

# ============================================
#   Linux Log File Analyzer
#   Author: Your Name
#   Description: Parses Apache/Nginx access
#   logs and generates a summary report
# ============================================

# --- Check if log file is provided ---
if [ -z "$1" ]; then
    echo "Usage: ./analyze_logs.sh <logfile>"
    echo "Example: ./analyze_logs.sh access.log"
    exit 1
fi

LOG_FILE="$1"

# --- Check if file exists ---
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: File '$LOG_FILE' not found!"
    exit 1
fi

# --- Output file ---
REPORT="report_$(date +%Y%m%d_%H%M%S).txt"

# --- Helper: divider line ---
divider() {
    echo "============================================" | tee -a "$REPORT"
}

# ============================================
# START REPORT
# ============================================
{
echo ""
divider
echo "       LINUX LOG FILE ANALYZER REPORT"
divider
echo "  File Analyzed : $LOG_FILE"
echo "  Generated On  : $(date)"
echo "  Total Entries : $(wc -l < "$LOG_FILE")"
divider
echo ""

# --- TOP 5 IP ADDRESSES ---
echo ">> TOP 5 IP ADDRESSES (Most Requests)"
echo ""
awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -5 | \
    awk '{printf "   %-5s requests  →  %s\n", $1, $2}'
echo ""

# --- TOP 5 MOST VISITED PAGES ---
divider
echo ">> TOP 5 MOST VISITED PAGES"
echo ""
awk '{print $7}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -5 | \
    awk '{printf "   %-5s visits  →  %s\n", $1, $2}'
echo ""

# --- STATUS CODE BREAKDOWN ---
divider
echo ">> HTTP STATUS CODE BREAKDOWN"
echo ""
awk '{print $9}' "$LOG_FILE" | sort | uniq -c | sort -rn | \
    awk '{
        if ($2 == "200") label="OK"
        else if ($2 == "404") label="Not Found"
        else if ($2 == "500") label="Server Error"
        else if ($2 == "301") label="Redirect"
        else label="Other"
        printf "   %-5s  [%s]  →  %s\n", $2, label, $1
    }'
echo ""

# --- ERROR RATE ---
divider
echo ">> ERROR SUMMARY"
echo ""
TOTAL=$(wc -l < "$LOG_FILE")
ERRORS_404=$(grep -c " 404 " "$LOG_FILE")
ERRORS_500=$(grep -c " 500 " "$LOG_FILE")
SUCCESS=$(grep -c " 200 " "$LOG_FILE")

echo "   Total Requests  : $TOTAL"
echo "   Successful (200): $SUCCESS"
echo "   404 Errors      : $ERRORS_404"
echo "   500 Errors      : $ERRORS_500"

# Calculate error percentage using awk
ERROR_PCT=$(awk "BEGIN {printf \"%.2f\", ($ERRORS_404 + $ERRORS_500) / $TOTAL * 100}")
echo "   Error Rate      : $ERROR_PCT%"
echo ""

# --- PEAK HOUR ---
divider
echo ">> PEAK TRAFFIC HOUR"
echo ""
awk '{print $4}' "$LOG_FILE" | cut -d: -f2 | sort | uniq -c | sort -rn | head -3 | \
    awk '{printf "   Hour %s:00  →  %s requests\n", $2, $1}'
echo ""

divider
echo "  Report saved to: $REPORT"
divider
echo ""

} | tee "$REPORT"
