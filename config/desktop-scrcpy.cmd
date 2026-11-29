@echo off
REM Fallback: run scrcpy on a PC, then send the picture to the TV over HDMI.
REM Example LAN IPs from this setup — change them if yours differ:
REM   Quest 3  = 192.168.1.36
REM   TOX3     = 192.168.1.43  (not used here; the PC talks to the headset)
REM
REM Headset must already accept ADB over Wi-Fi (see scripts/quest-adb-wifi.ps1).
REM scrcpy must be on PATH, or replace "scrcpy" with the full path to scrcpy.exe.

scrcpy --tcpip=192.168.1.36:5555 --crop=1600:1600:232:304 --max-size=1280 --video-bit-rate=6M --max-fps=60 --no-audio
