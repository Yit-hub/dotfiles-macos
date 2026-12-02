#!/bin/sh

# Clicking the item toggles the connection name label on/off. The state is
# kept in a marker file so it survives script invocations (updates) and
# sketchybar restarts. The icon stays visible either way.
STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/sketchybar"
STATE_FILE="$STATE_DIR/wifi_label_hidden"

case "$1" in
toggle)
  NAME="${2:-$NAME}"
  if [ -f "$STATE_FILE" ]; then
    rm -f "$STATE_FILE"
  else
    mkdir -p "$STATE_DIR"
    : >"$STATE_FILE"
  fi
  ;;
esac

# Hardware port name backing a network interface (e.g. "USB 10/100/1000 LAN")
hardware_port_for() {
  networksetup -listallhardwareports | awk -v dev="$1" '
    /^Hardware Port: / { port = substr($0, 16) }
    /^Device: / && $2 == dev { print port; exit }
  '
}

# The interface carrying the default route is the connection actually in use
DEFAULT_IFACE="$(route -n get default 2>/dev/null | awk '/interface: /{print $2; exit}')"
PORT_NAME="$(hardware_port_for "$DEFAULT_IFACE")"

case "$PORT_NAME" in
*[Ee]thernet* | *LAN*)
  ICON="􀆪"
  CONNECTION="Ethernet"
  ;;
*)
  ICON="􀙇"
  # Get the current Wi-Fi SSID
  CONNECTION=$(networksetup -listpreferredwirelessnetworks en0 | sed -n '2 p' | tr -d '\t')
  # If the Wi-Fi name is empty, set a default value (e.g., "No Wi-Fi")
  if [ -z "$CONNECTION" ]; then
    CONNECTION="Offline"
  fi
  ;;
esac

# Set the connection state in SketchyBar
if [ -f "$STATE_FILE" ]; then
  sketchybar --set "$NAME" icon="$ICON" label.drawing=off
else
  sketchybar --set "$NAME" icon="$ICON" label="$CONNECTION" label.drawing=on
fi
