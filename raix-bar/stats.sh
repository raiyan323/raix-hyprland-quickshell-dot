#!/usr/bin/env bash

while true; do
    read -ra a < /proc/stat
    total1=0
    for i in {1..8}; do
        ((total1 += a[i]))
    done
    idle1=$((a[4] + a[5]))

    sleep 1

    read -ra b < /proc/stat
    total2=0
    for i in {1..8}; do
        ((total2 += b[i]))
    done
    idle2=$((b[4] + b[5]))

    delta=$((total2 - total1))
    cpu=0
    if ((delta > 0)); then
        cpu=$((100 * (delta - idle2 + idle1) / delta))
    fi

    ram=$(awk '
        /MemTotal:/ { total=$2 }
        /MemAvailable:/ { available=$2 }
        END { printf "%.0f", 100*(total-available)/total }
    ' /proc/meminfo)

    temp="N/A"
    for dir in /sys/class/hwmon/hwmon*; do
        if [[ -r "$dir/name" ]] &&
           [[ $(<"$dir/name") == "coretemp" ]] &&
           [[ -r "$dir/temp1_input" ]]; then
            value=$(<"$dir/temp1_input")
            temp="$((value / 1000))°C"
            break
        fi
    done

    printf '%s %s %s\n' "$cpu" "$ram" "$temp"
done