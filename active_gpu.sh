#!/bin/bash

# Check if any processes are active on the NVIDIA GPU
NV_PROC=$(nvidia-smi --query-compute-apps=name --format=csv,noheader)

if [ ! -z "$NV_PROC" ]; then
    # NVIDIA is doing work!
    echo "<img>/usr/share/icons/Papirus/24x24/apps/nvidia.svg</img>"
    echo "<txt> NVIDIA </txt>"
    echo "<tool>Processes on GPU:
$NV_PROC</tool>"
else
    # Only Intel/Desktop rendering
    echo "<img>/usr/share/icons/Papirus/24x24/apps/intel.svg</img>"
    echo "<txt> Intel </txt>"
    echo "<tool>NVIDIA Idle</tool>"
fi
