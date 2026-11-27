#!/bin/bash
# telemetry.sh - one JSON line for the dashboard's Telemetry page (eww defpoll, only while that page shows).
# CPU load, RAM and CPU temperature come from eww itself (EWW_CPU, EWW_RAM, EWW_TEMPS); this adds the rest.

BAT=/sys/class/power_supply/BAT1
AC=/sys/class/power_supply/ADP1

# CPU clock: average of all cores, in GHz
ghz=$(awk '{ s += $1; n++ } END { printf "%.1f", s / n / 1000000 }' \
  /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq)

mode=$(powerprofilesctl get 2>/dev/null || echo unknown)
ac=$([ "$(cat $AC/online)" = 1 ] && echo true || echo false)

# NVIDIA: watts, °C, load %, P-state (P8 = idle). Empty if the driver is not answering.
IFS=', ' read -r gpu_w gpu_temp gpu_load gpu_p < <(
  timeout 2 nvidia-smi --query-gpu=power.draw,temperature.gpu,utilization.gpu,pstate \
    --format=csv,noheader,nounits 2>/dev/null)

# Battery: this one reports charge (µAh) and current (µA), not energy and power
read -r pct < $BAT/capacity
read -r status < $BAT/status
read -r now < $BAT/charge_now
read -r full < $BAT/charge_full
read -r design < $BAT/charge_full_design
read -r cur < $BAT/current_now
read -r volt < $BAT/voltage_now
battery=$(awk -v now="$now" -v full="$full" -v design="$design" -v cur="$cur" -v volt="$volt" -v st="$status" '
  BEGIN {
    rate = cur * volt / 1e12                       # W
    health = full / design * 100
    h = 0
    if (cur > 0 && st == "Discharging") h = now / cur
    if (cur > 0 && st == "Charging")    h = (full - now) / cur
    time = (h > 0) ? sprintf("%dh %02dm", int(h), int((h - int(h)) * 60)) : ""
    printf "\"rate\": %.1f, \"health\": %d, \"time\": \"%s\"", rate, health, time
  }')

# Top 5 processes by CPU right now (second sample of top: the first one is since boot)
top_json=$(top -b -n 2 -d 0.5 -w 200 -o %CPU |
  awk '/^top -/ { frame++ } frame == 2 && seen && NF >= 12 && $12 != "top" && n < 5 {
         name = $12; gsub(/["\\]/, "", name)
         printf "%s{\"name\": \"%s\", \"cpu\": %.0f, \"mem\": %.1f}", (n ? ", " : ""), name, $9, $10; n++ }
       frame == 2 && /^ *PID/ { seen = 1 }')

printf '{"ghz": %s, "mode": "%s", "ac": %s, ' "$ghz" "$mode" "$ac"
printf '"gpu": {"w": %s, "temp": %s, "load": %s, "pstate": "%s"}, ' \
  "${gpu_w:-0}" "${gpu_temp:-0}" "${gpu_load:-0}" "${gpu_p:-off}"
printf '"bat": {"pct": %s, "status": "%s", %s}, ' "$pct" "$status" "$battery"
printf '"top": [%s]}\n' "$top_json"
