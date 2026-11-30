#!/bin/bash
# mineos-java-ram.sh - Auto-calculate optimal Java -Xmx for Minecraft
# Outputs: -Xmx<value>M

set -euo pipefail

# Get total RAM in MB
TOTAL_RAM_MB=$(grep MemTotal /proc/meminfo | awk '{print int($2/1024)}')

# Calculate Java heap based on total RAM
# <=4GB: 2048M (2GB)
# <=8GB: 3584M (3.5GB)
# >8GB: 6144M (6GB) - but cap at 75% of RAM
if [ "$TOTAL_RAM_MB" -le 4096 ]; then
    HEAP_MB=2048
elif [ "$TOTAL_RAM_MB" -le 8192 ]; then
    HEAP_MB=3584
else
    HEAP_MB=$((TOTAL_RAM_MB * 3 / 4))
    # Cap at 12GB for 16GB+ systems
    [ "$HEAP_MB" -gt 12288 ] && HEAP_MB=12288
fi

echo "-Xmx${HEAP_MB}M"