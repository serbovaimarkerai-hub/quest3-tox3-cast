#!/usr/bin/env bash
# Enable ADB over Wi-Fi on a Quest 3, then connect to it.
# ADB = Android Debug Bridge, a command-line tool that talks to the headset.
#
# First time after a headset reboot: plug the Quest into this machine with USB,
# unlock the headset, accept "Allow USB debugging" if asked, then run this.
# `adb tcpip 5555` does not survive a reboot — you have to do this again.
#
# Example:
#   ./quest-adb-wifi.sh
#   ADB=/opt/platform-tools/adb QUEST_IP=192.168.1.36 ./quest-adb-wifi.sh

set -euo pipefail

ADB="${ADB:-adb}"
QUEST_IP="${QUEST_IP:-192.168.1.36}"
PORT="${PORT:-5555}"
WAIT_SECONDS="${WAIT_SECONDS:-3}"
TARGET="${QUEST_IP}:${PORT}"

if ! command -v "$ADB" >/dev/null 2>&1 && [[ ! -x "$ADB" ]]; then
  echo "adb not found: $ADB" >&2
  echo "Set ADB to the full path of the adb binary." >&2
  exit 1
fi

echo "adb: $ADB"
echo "target: $TARGET"
echo

echo "Devices currently seen by adb:"
"$ADB" devices -l
echo

echo "Switching the USB-connected headset to TCP mode on port $PORT ..."
if ! "$ADB" tcpip "$PORT"; then
  echo "adb tcpip failed. Plug the headset in over USB and accept the debug prompt." >&2
  exit 1
fi

echo "Waiting ${WAIT_SECONDS}s for the daemon to listen on Wi-Fi..."
sleep "$WAIT_SECONDS"

echo "Connecting to $TARGET ..."
if ! "$ADB" connect "$TARGET"; then
  echo "adb connect failed. Check the IP, that the VPN is off, and that both devices are on the same LAN." >&2
  exit 1
fi

echo
echo "Devices after connect:"
"$ADB" devices -l
