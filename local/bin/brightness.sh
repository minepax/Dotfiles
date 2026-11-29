#!/usr/bin/env bash

STEP=10
CACHE="/tmp/external_monitor_brightness"

# Initialize cache if missing
[ ! -f "$CACHE" ] && echo 50 >"$CACHE"
CURRENT=$(cat "$CACHE")

if [ "$1" == "up" ]; then
    NEW=$((CURRENT + STEP > 100 ? 100 : CURRENT + STEP))
else
    NEW=$((CURRENT - STEP < 0 ? 0 : CURRENT - STEP))
fi

echo "$NEW" >"$CACHE"

# Instant OSD popup
swayosd-client --brightness="$NEW" >/dev/null 2>&1 &

# Non-blocking hardware write
# ddcutil --sn PB9H184B03042 setvcp 10 $NEW --noverify >/dev/null 2>&1 &

# Instant bus lookup for HDMI-A-1 via kernel sysfs
# BUS=$(ls -d /sys/class/drm/card*-HDMI-A-1/i2c-* 2>/dev/null | grep -o '[0-9]\+' | head -n 1)

# High-speed hardware write
# if [ -n "$BUS" ]; then
#     ddcutil --bus="$BUS" setvcp 10 "$NEW" --noverify --sleep-multiplier 0.1 >/dev/null 2>&1 &
# else
#     ddcutil --sn PB9H184B03042 setvcp 10 "$NEW" --noverify --sleep-multiplier 0.1 >/dev/null 2>&1 &
# fi

# Fast dynamic bus lookup
BUS=$(ls -d /sys/class/drm/card*-HDMI-A-1/i2c-* 2>/dev/null | grep -o '[0-9]\+' | head -n 1)

# Zero-delay hardware write
if [ -n "$BUS" ]; then
    ddcutil --bus="$BUS" setvcp 10 "$NEW" --noverify --sleep-multiplier 0 >/dev/null 2>&1 &
else
    ddcutil --sn PB9H184B03042 setvcp 10 "$NEW" --noverify --sleep-multiplier 0 >/dev/null 2>&1 &
fi
