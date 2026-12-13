#!/bin/bash
# ~/.config/polybar/scripts/audio-bt.sh

# Colors matching your theme
primary="#cba6f7"
secondary="#a6e3a1"
tertiary="#EBCB8B"
alert="#f38ba8"
disabled="#45475a"

# 1. Get Volume & Mute Status (works with PipeWire & PulseAudio via pactl)
vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '\d+(?=%)' | head -n 1)
mute=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')

# 2. Check for Connected Bluetooth Audio Device
bt_mac=$(bluetoothctl devices Connected | awk '{print $2}' | head -n 1)

if [ -n "$bt_mac" ]; then
    # Headphone connected
    if [ "$mute" == "yes" ]; then
        vol_str="%{F$disabled}󰟎 muted%{F-}"
    else
        vol_str="%{F$primary}%{F-} $vol%"
    fi

    # 3. Fetch Bluetooth Battery Percentage
    # Try bluetoothctl first, fallback to upower if empty
    bat=$(bluetoothctl info "$bt_mac" | grep -Po 'Battery Percentage:.*\(\K\d+(?=\))')
    if [ -z "$bat" ]; then
        mac_underscore=${bt_mac//:/_}
        bat=$(upower -i "/org/freedesktop/UPower/devices/headset_dev_${mac_underscore}" 2>/dev/null | grep -Po 'percentage:\s*\K\d+')
    fi

    # Format battery just like your battery-status.sh
    if [ -n "$bat" ]; then
        if [ "$bat" -ge 90 ]; then
            b_icon="󰁹"; b_color="$secondary"
        elif [ "$bat" -ge 70 ]; then
            b_icon="󰂁"; b_color="#89b4fa"
        elif [ "$bat" -ge 40 ]; then
            b_icon="󰁽"; b_color="#89b4fa"
        elif [ "$bat" -ge 15 ]; then
            b_icon="󰁼"; b_color="$tertiary"
        else
            b_icon="󰁺"; b_color="$alert"
        fi
        echo "$vol_str %{F$b_color}$b_icon%{F-} $bat%"
    else
        # Connected, but headphone doesn't report battery
        echo "$vol_str"
    fi
else
    # Laptop Speakers (Default behavior)
    if [ "$mute" == "yes" ]; then
        echo "%{F$disabled}󰝟 muted%{F-}"
    else
        echo "%{F$primary}󰕾%{F-} $vol%"
    fi
fi
