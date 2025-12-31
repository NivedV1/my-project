#!/bin/bash

# ---------- SAFE ENV ----------
export HOME=/home/prime
export PATH=/usr/bin:/bin

LOGFILE="/home/prime/Scripts/battery_log.csv"

# Detect battery
BATTERY=$(/bin/ls /sys/class/power_supply | /bin/grep BAT | /usr/bin/head -n 1)
[ -z "$BATTERY" ] && exit 0

BAT="/sys/class/power_supply/$BATTERY"

DATE=$(/bin/date +"%Y-%m-%d")


# Cycle count
if [ -f "$BAT/cycle_count" ]; then
    CYCLES=$(/bin/cat "$BAT/cycle_count")
else
    CYCLES="N/A"
fi

# Battery health
if [ -f "$BAT/energy_full" ] && [ -f "$BAT/energy_full_design" ]; then
    FULL=$(/bin/cat "$BAT/energy_full")
    DESIGN=$(/bin/cat "$BAT/energy_full_design")
    HEALTH=$(/usr/bin/awk "BEGIN { printf \"%.2f\", ($FULL/$DESIGN)*100 }")
elif [ -f "$BAT/charge_full" ] && [ -f "$BAT/charge_full_design" ]; then
    FULL=$(/bin/cat "$BAT/charge_full")
    DESIGN=$(/bin/cat "$BAT/charge_full_design")
    HEALTH=$(/usr/bin/awk "BEGIN { printf \"%.2f\", ($FULL/$DESIGN)*100 }")
else
    HEALTH="N/A"
fi

# Write header once (REAL CSV)
if [ ! -f "$LOGFILE" ]; then
    echo "Date,Cycle_Count,Battery_Health_Percent" > "$LOGFILE"
fi

# Append CSV row
echo "$DATE,$CYCLES,$HEALTH" >> "$LOGFILE"
