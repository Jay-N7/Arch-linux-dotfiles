#!/usr/bin/env bash
# ~/scripts/shader-cost.sh — measure what the Hyprland mono screen shader costs.
#
# Alternates shader OFF / ON for several rounds (A-B-A-B cancels out drift) and
# reports, per state, averaged over all rounds:
#   - battery draw (W)                     <- what actually costs battery life
#   - Hyprland GPU render time (% busy)    <- from i915 fdinfo, no root needed
#   - GPU idle residency RC6 (%)           <- higher = GPU asleep more = less power
#   - average GPU clock (MHz)
#   - Hyprland CPU (%)
#   - Hyprland RAM (RSS) and GPU memory
#   - package + iGPU power from RAPL (W)   <- only if energy_uj is readable (see the RAPL line it prints)
#
# usage: shader-cost.sh [seconds_per_phase=60] [rounds=3]
# Run on battery, fixed brightness, nothing else running. Don't touch anything
# for an "idle" test; play a video / scroll for an "active" test.
# The sampler only reads sysfs files with bash builtins once a second, so it
# adds (almost) nothing itself and adds the same amount to both states.

SECS=${1:-60}
ROUNDS=${2:-3}
SETTLE=${SETTLE:-10}
SHADER="${SHADER:-$HOME/.config/hypr/shaders/eink.frag}"   # SHADER=... to test another one

BAT=/sys/class/power_supply/BAT0
GT=$(ls -d /sys/class/drm/card*/gt/gt0 2>/dev/null | head -1)
GTDEV=$(dirname "$(dirname "$GT")")
RAPL_PKG=/sys/class/powercap/intel-rapl:0/energy_uj
RAPL_GPU=/sys/class/powercap/intel-rapl:0:1/energy_uj   # "uncore" = iGPU on Alder Lake
HPID=$(pgrep -x Hyprland)

[ -n "$HPID" ] || { echo "Hyprland not running" >&2; exit 1; }
read -r st < "$BAT/status"
[ "$st" = "Discharging" ] || echo "WARNING: battery is '$st' — unplug the charger, battery draw is meaningless otherwise." >&2
RAPL=0; [ -r "$RAPL_PKG" ] && RAPL=1

set_shader() {  # $1 = path or ""
  hyprctl eval "hl.config({ decoration = { screen_shader = \"$1\" } })" >/dev/null
}
# always leave the shader OFF when we exit (matches your Super+D state = off)
trap 'set_shader ""; echo; echo "shader restored to OFF"' EXIT INT TERM

# Hyprland's GPU render ns + its GPU memory (KiB), summed over unique drm clients
gpu_stats() {
  local fd line id render mem; declare -A seen; render=0; mem=0
  for fd in /proc/$HPID/fdinfo/*; do
    id=""
    while read -r line; do
      case $line in
        drm-client-id:*) id=${line##*:}; id=${id//[[:space:]]/}
                         [ -n "${seen[$id]}" ] && { id=dup; break; }; seen[$id]=1 ;;
        drm-engine-render:*) v=${line#*:}; v=${v% ns}; render=$((render + ${v//[[:space:]]/})) ;;
        drm-total-system0:*) v=${line#*:}; v=${v% KiB}; mem=$((mem + ${v//[[:space:]]/})) ;;
      esac
    done 2>/dev/null < "$fd"
  done 2>/dev/null
  echo "$render $mem"
}
cpu_ticks() { local a; read -ra a < /proc/$HPID/stat; echo $(( a[13] + a[14] )); }
rss_kb()    { local k v u; while read -r k v u; do [ "$k" = "VmRSS:" ] && { echo "$v"; return; }; done < /proc/$HPID/status; }

HZ=$(getconf CLK_TCK)
declare -A SUM N

measure() {  # $1 = label
  local label=$1 i c v p_sum=0 p_n=0 f f_sum=0
  local g0 g1 m1 c0 c1 r0 r1 e0 e1 u0 u1 t0 t1
  read -r g0 _ < <(gpu_stats); c0=$(cpu_ticks); read -r r0 < "$GT/rc6_residency_ms"
  [ $RAPL = 1 ] && { read -r e0 < "$RAPL_PKG"; read -r u0 < "$RAPL_GPU"; }
  t0=$EPOCHREALTIME
  for ((i = 0; i < SECS; i++)); do
    sleep 1
    read -r c < "$BAT/current_now"; read -r v < "$BAT/voltage_now"
    p_sum=$(( p_sum + c / 1000 * (v / 1000) ))          # µW
    read -r f < "$GTDEV/gt_act_freq_mhz" 2>/dev/null || read -r f < "$GTDEV/gt_cur_freq_mhz"
    f_sum=$(( f_sum + f )); p_n=$((p_n + 1))
    printf '\r  %-4s %3d/%ds' "$label" $((i + 1)) "$SECS"
  done
  t1=$EPOCHREALTIME
  read -r g1 m1 < <(gpu_stats); c1=$(cpu_ticks); read -r r1 < "$GT/rc6_residency_ms"
  [ $RAPL = 1 ] && { read -r e1 < "$RAPL_PKG"; read -r u1 < "$RAPL_GPU"; }

  local el_ms=$(( (${t1/./} - ${t0/./}) / 1000 ))       # elapsed ms
  local vals=(
    "bat_mw:$(( p_sum / p_n / 1000 ))"
    "gpu_busy_x100:$(( (g1 - g0) / 100 / el_ms ))"       # ns/ms*100/1e6 → % ×100
    "rc6_x100:$(( (r1 - r0) * 10000 / el_ms ))"
    "freq:$(( f_sum / p_n ))"
    "cpu_x100:$(( (c1 - c0) * 10000000 / HZ / el_ms ))"
    "rss_kb:$(rss_kb)"
    "gpumem_kb:$m1"
  )
  [ $RAPL = 1 ] && vals+=( "pkg_mw:$(( (e1 - e0) / el_ms ))" "igpu_mw:$(( (u1 - u0) / el_ms ))" )
  # a failed read (e.g. a /proc file that couldn't be read at that instant) leaves a value
  # empty: drop that whole phase instead of half-adding it and skewing the averages
  local kv; for kv in "${vals[@]}"; do
    [[ ${kv#*:} =~ ^-?[0-9]+$ ]] || { printf '\r  %-4s phase discarded (could not read %s)\n' "$label" "${kv%%:*}"; return; }
  done
  for kv in "${vals[@]}"; do
    SUM[$label.${kv%%:*}]=$(( ${SUM[$label.${kv%%:*}]:-0} + ${kv#*:} ))
  done
  N[$label]=$(( ${N[$label]:-0} + 1 ))
  printf '\r  %-4s done: %s\n' "$label" "$(printf '%s ' "${vals[@]}")"
}

echo "Measuring: $ROUNDS rounds x (OFF ${SECS}s + ON ${SECS}s), ${SETTLE}s settle after each switch."
echo "Total ≈ $(( ROUNDS * 2 * (SECS + SETTLE) / 60 )) min. RAPL: $([ $RAPL = 1 ] && echo yes || echo 'no (for package/iGPU watts first run: sudo chmod o+r /sys/class/powercap/intel-rapl:0/energy_uj /sys/class/powercap/intel-rapl:0:1/energy_uj  — resets on reboot)')"
echo "Don't touch anything until it finishes (unless you're doing an 'active' test)."
for ((r = 1; r <= ROUNDS; r++)); do
  echo "round $r/$ROUNDS"
  set_shader "";        sleep $SETTLE; measure OFF
  set_shader "$SHADER"; sleep $SETTLE; measure ON
done
set_shader ""

avg() { local n=${N[$1]:-0}; (( n > 0 )) && echo $(( ${SUM[$1.$2]:-0} / n )) || echo 0; }
fx()  { local v=$1 d=$2 s=""; (( v < 0 )) && { s=-; v=$(( -v )); }   # fixed-point, keeps sign
        printf '%s%d.%0*d' "$s" $(( v / 10**d )) "$d" $(( v % 10**d )); }
pct() { fx "$1" 2; }
w()   { fx "$1" 3; }

read -r cf < "$BAT/charge_full"; read -r vmin < "$BAT/voltage_min_design" 2>/dev/null || vmin=11400000
wh=$(( cf / 1000 * (vmin / 1000) / 1000 ))              # mWh

echo
echo "=================== averages ($ROUNDS rounds) ==================="
printf '%-26s %12s %12s %12s\n' "" OFF ON "ON - OFF"
row() { printf '%-26s %12s %12s %12s\n' "$1" "$2" "$3" "$4"; }
o=$(avg OFF bat_mw); n=$(avg ON bat_mw);           row "battery draw (W)"        "$(w $o)" "$(w $n)" "$(w $((n - o)))"
[ $RAPL = 1 ] && { o=$(avg OFF pkg_mw); n=$(avg ON pkg_mw); row "CPU package (W, RAPL)" "$(w $o)" "$(w $n)" "$(w $((n - o)))"
                   o=$(avg OFF igpu_mw); n=$(avg ON igpu_mw); row "iGPU (W, RAPL)"      "$(w $o)" "$(w $n)" "$(w $((n - o)))"; }
o=$(avg OFF gpu_busy_x100); n=$(avg ON gpu_busy_x100); row "Hyprland GPU busy (%)" "$(pct $o)" "$(pct $n)" "$(pct $((n - o)))"
o=$(avg OFF rc6_x100); n=$(avg ON rc6_x100);       row "GPU asleep RC6 (%)"      "$(pct $o)" "$(pct $n)" "$(pct $((n - o)))"
o=$(avg OFF freq); n=$(avg ON freq);               row "GPU clock (MHz)"         "$o" "$n" "$((n - o))"
o=$(avg OFF cpu_x100); n=$(avg ON cpu_x100);       row "Hyprland CPU (%)"        "$(pct $o)" "$(pct $n)" "$(pct $((n - o)))"
o=$(avg OFF rss_kb); n=$(avg ON rss_kb);           row "Hyprland RAM (MiB)"      "$((o / 1024))" "$((n / 1024))" "$(( (n - o) / 1024 ))"
o=$(avg OFF gpumem_kb); n=$(avg ON gpumem_kb);     row "Hyprland GPU mem (MiB)"  "$((o / 1024))" "$((n / 1024))" "$(( (n - o) / 1024 ))"
o=$(avg OFF bat_mw); n=$(avg ON bat_mw)
[ "$o" -gt 0 ] && [ "$n" -gt 0 ] && {
  echo
  echo "Battery life at this load (full charge ≈ $(( wh / 1000 )) Wh):"
  echo "  shader OFF: $(( wh * 60 / o / 60 ))h $(( wh * 60 / o % 60 ))m    shader ON: $(( wh * 60 / n / 60 ))h $(( wh * 60 / n % 60 ))m"
}
echo "Battery draw is noisy (±0.2 W is normal); trust it more with longer phases / more rounds."
