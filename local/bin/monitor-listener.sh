#!/usr/bin/env bash

EXTERNAL_MON="HDMI-A-1"

handle() {
    local event="${1%%>>*}"
    local data="${1#*>>}"

    case "$event" in
    monitorremoved | monitorremovedv2)
        # Only proceed if the event involves the HDMI monitor
        if [[ "$data" == *"$EXTERNAL_MON"* ]]; then

            # Give Hyprland a split second to update its hardware state
            sleep 0.5

            # Check if the monitor is actually physically disconnected from the machine.
            # If the monitor is just disabled via software, it still shows up in 'monitors all'.
            if ! hyprctl monitors all | grep -q "$EXTERNAL_MON"; then
                ~/.local/bin/rofi-display-manager.sh "Internal Only" &
            fi

        fi
        ;;
    esac
}

socat -U - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock | while read -r line; do handle "$line"; done
