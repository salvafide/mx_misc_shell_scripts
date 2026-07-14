#!/bin/bash

# --- DATA GATHERING ---

# CPU: Load, Temp, and the "Top Hog" process
CPU_LOAD=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
CPU_TEMP=$(sensors | grep -m1 "Package id 0:" | awk '{print $4}' | sed 's/+//')
CPU_INFO="$CPU_LOAD% ($CPU_TEMP)"
CPU_HOG=$(ps -eo comm,%cpu --sort=-%cpu | head -n 2 | tail -n 1)

# RAM: Used/Total and the "Top Hog" process
RAM_USED=$(free -h | awk '/^Mem:/ {print $3"/"$2}')
RAM_HOG=$(ps -eo comm,%mem --sort=-%mem | head -n 2 | tail -n 1)

# GPU: Load, Temp, and Active App (Godot check)
if nvidia-smi > /dev/null 2>&1; then
    GPU_TEMP=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits)
    GPU_LOAD=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits)
    GPU_APP=$(nvidia-smi --query-compute-apps=name --format=csv,noheader | head -n 1)
    [ -z "$GPU_APP" ] && GPU_APP="None (Idle)"
    GPU_INFO="NV: $GPU_LOAD% ($GPU_TEMP°C)"
else
    GPU_INFO="NV: IDLE"
    GPU_APP="N/A"
fi

# --- OUTPUT ---

# The visible text on the panel
echo "<txt><span color='#88C0D0'>CPU:</span> $CPU_INFO | <span color='#88C0D0'>RAM:</span> $RAM_USED | <span color='#88C0D0'>$GPU_INFO</span></txt>"

# The "Interesting" stuff on hover
echo "<tool>--- System Details ---
CPU Hog:  $CPU_HOG
RAM Hog:  $RAM_HOG
GPU App:  $GPU_APP
-----------------------
Uptime:   $(uptime -p | sed 's/up //')</tool>"
