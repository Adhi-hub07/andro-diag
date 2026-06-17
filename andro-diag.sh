#!/usr/bin/env bash
set -uo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
ok="✅"; warn="⚠️"; bad="❌"; info="ℹ️"

usage() {
  echo "╔══════════════════════════════════════════╗"
  echo "║        andro-diag — Android Diagnostics  ║"
  echo "╚══════════════════════════════════════════╝"
  echo ""
  echo "Usage: ./andro-diag.sh [option]"
  echo ""
  echo "Options:"
  echo "  all           Full device scan (default)"
  echo "  thermal       Check temperature sensors"
  echo "  memory        RAM + swap + CMA analysis"
  echo "  storage       Partition usage + large files"
  echo "  boot          Boot time + dex2oat analysis"
  echo "  apps          List installed apps by type"
  echo "  network       Network interfaces + DNS"
  echo "  camera        Camera sensors + CMA health"
  echo "  security      Root status + encryption + patch level"
  echo "  cleanup       Find safe-to-remove junk"
  echo "  score         Device health score"
  echo ""
  echo "Examples:"
  echo "  ./andro-diag.sh all       # Full diagnosis"
  echo "  ./andro-diag.sh thermal   # Temperature only"
  echo "  ./andro-diag.sh score     # Health score"
  exit 0
}

MODE="${1:-all}"
[ "$MODE" = "-h" ] || [ "$MODE" = "--help" ] && usage

section() { echo -e "\n${CYAN}═══════════════════════════════════════${NC}"; echo -e "${CYAN}  $1${NC}"; echo -e "${CYAN}═══════════════════════════════════════${NC}"; }
pass() { echo -e "  ${GREEN}${ok}${NC} $1"; }
warn() { echo -e "  ${YELLOW}${warn}${NC} $1"; }
fail() { echo -e "  ${RED}${bad}${NC} $1"; }
info() { echo -e "  ${info} $1"; }

# ─── THERMAL ───
thermal_check() {
  section "THERMAL SENSORS"
  local zones=()
  while IFS= read -r z; do zones+=("$z"); done < <(find /sys/class/thermal -maxdepth 1 -name "thermal_zone*" 2>/dev/null || true)
  [ ${#zones[@]} -eq 0 ] && { fail "No thermal data (run in Termux on Android)"; return; }

  local faults=0 hot=0 ok_count=0
  for zone in "${zones[@]}"; do
    local name=$(cat "$zone/type" 2>/dev/null || echo "unknown")
    local raw=$(cat "$zone/temp" 2>/dev/null || echo "-99999")
    local temp=$((raw / 1000))
    if [ "$temp" -lt -20 ] || [ "$temp" -gt 120 ]; then
      fail "$name = ${temp}°C (FAULTY)"; faults=$((faults + 1))
    elif [ "$temp" -gt 70 ]; then
      warn "$name = ${temp}°C (HOT)"; hot=$((hot + 1))
    elif [ "$temp" -lt 0 ]; then
      fail "$name = ${temp}°C (UNUSABLE)"; faults=$((faults + 1))
    else
      ok_count=$((ok_count + 1))
    fi
  done
  echo ""
  echo "  Sensors: ${ok_count} OK, ${hot} hot, ${faults} faulty"
  [ $faults -gt 0 ] && fail "$faults sensor(s) faulty — service center if persistent" || pass "All sensors OK"
}

# ─── MEMORY ───
memory_check() {
  section "MEMORY"
  [ ! -f /proc/meminfo ] && { fail "No /proc/meminfo"; return; }
  local total=$(awk '/MemTotal/{print $2}' /proc/meminfo)
  local avail=$(awk '/MemAvailable/{print $2}' /proc/meminfo)
  local swap_total=$(awk '/SwapTotal/{print $2}' /proc/meminfo)
  local swap_free=$(awk '/SwapFree/{print $2}' /proc/meminfo)
  local cma_total=$(awk '/CmaTotal/{print $2}' /proc/meminfo)
  local cma_free=$(awk '/CmaFree/{print $2}' /proc/meminfo)

  local total_mb=$((total / 1024)); local avail_mb=$((avail / 1024))
  local swap_used_kb=$(( swap_total - swap_free ))
  local swap_used_mb=$(( swap_used_kb / 1024 ))
  local swap_pct=""
  [ $swap_total -gt 0 ] && swap_pct=$(( swap_used_kb * 100 / swap_total ))

  echo -e "  RAM: ${total_mb}MB total, ${avail_mb}MB available"
  if [ $avail_mb -gt 2000 ]; then pass "RAM healthy"
  elif [ $avail_mb -gt 1000 ]; then warn "RAM moderate"
  else fail "RAM critically low"; fi

  if [ -n "$swap_pct" ]; then
    echo -e "  Swap: ${swap_used_mb}MB / $((swap_total / 1024))MB (${swap_pct}%)"
    [ $swap_pct -gt 60 ] && fail "Swap high — memory pressure" || pass "Swap OK"
  fi

  if [ $cma_total -gt 0 ]; then
    local cma_free_mb=$((cma_free / 1024)); local cma_total_mb=$((cma_total / 1024))
    local cma_pct=$(( (cma_total - cma_free) * 100 / cma_total ))
    echo -e "  CMA: ${cma_free_mb}MB free / ${cma_total_mb}MB (${cma_pct}% used)"
    [ $cma_pct -gt 95 ] && fail "CMA exhausted — camera may fail" || pass "CMA OK"
  fi
}

# ─── STORAGE ───
storage_check() {
  section "STORAGE"
  for mount in "/" "/odm" "/vendor" "/system"; do
    local data=$(df -h "$mount" 2>/dev/null | awk 'NR==2{print "  " $6 ": " $3 " used / " $2 " (" $5 ")"}')
    [ -n "$data" ] && echo -e "$data"
  done
  local odm_pct=$(df /odm 2>/dev/null | awk 'NR==2{print $5}' | tr -d '%')
  [ -n "$odm_pct" ] && [ "$odm_pct" -gt 90 ] && fail "ODM ${odm_pct}% full — OTA may fail"
  local sys_pct=$(df /system 2>/dev/null | awk 'NR==2{print $5}' | tr -d '%')
  [ -n "$sys_pct" ] && [ "$sys_pct" -gt 90 ] && fail "System ${sys_pct}% full"
}

# ─── BOOT ───
boot_check() {
  section "BOOT ANALYSIS"
  local app_count=$(timeout 5 pm list packages 2>/dev/null | wc -l) || app_count=0
  local sys_apps=$(ls /system/app/ 2>/dev/null | wc -l) || sys_apps=0
  local priv_apps=$(ls /system/priv-app/ 2>/dev/null | wc -l) || priv_apps=0
  local dex2oat=$(getprop dalvik.vm.dex2oat64.enabled 2>/dev/null || echo "unknown")
  local dexopt_first=$(getprop pm.dexopt.first-boot 2>/dev/null || echo "unknown")
  local crypto=$(getprop ro.crypto.state 2>/dev/null || echo "unknown")

  echo -e "  Apps: ${app_count} total (${sys_apps} system + ${priv_apps} privileged)"
  [ "$app_count" -gt 300 ] && fail "${app_count} apps — slows boot" || pass "App count OK"
  echo -e "  dex2oat64: ${dex2oat}"
  echo -e "  dexopt: ${dexopt_first}"
  echo -e "  Encryption: ${crypto}"
  [ "$crypto" = "encrypted" ] && info "Encryption adds 10-30s to boot"
}

# ─── APPS ───
apps_check() {
  section "INSTALLED APPS"
  local user=$(timeout 5 pm list packages -3 2>/dev/null | wc -l) || user=0
  local sys=$(ls /system/app/ 2>/dev/null | wc -l) || sys=0
  local priv=$(ls /system/priv-app/ 2>/dev/null | wc -l) || priv=0
  echo -e "  Total: $((user + sys + priv))"
  echo -e "  User: $user | System: $sys | Privileged: $priv"
  echo ""
  echo -e "  ${YELLOW}User apps:${NC}"
  timeout 5 pm list packages -3 2>/dev/null | sed 's/package://' | while read p; do echo "    $p"; done || true
}

# ─── NETWORK ───
network_check() {
  section "NETWORK"
  for iface in lo rmnet_data0 rmnet_data1 wlan0; do
    local state=$(cat /sys/class/net/$iface/operstate 2>/dev/null || true)
    [ -n "$state" ] && echo -e "  $iface: $state"
  done
  local dns=$(getprop net.dns1 2>/dev/null || getprop net.rmnet_data0.dns1 2>/dev/null || echo "")
  [ -n "$dns" ] && echo -e "  DNS: $dns"
}

# ─── CAMERA ───
camera_check() {
  section "CAMERA"
  local found=0
  for z in /sys/class/thermal/thermal_zone*/; do
    [ ! -f "$z/type" ] && continue
    local t=$(cat "$z/type" 2>/dev/null)
    if [[ "$t" == *camera* ]]; then
      local temp=$(cat "$z/temp" 2>/dev/null)
      echo -e "  ${t}: $((temp / 1000))°C"
      found=$((found + 1))
    fi
  done
  [ $found -eq 0 ] && echo -e "  No camera thermal data"
  memory_check | grep CMA || true
}

# ─── SECURITY ───
security_check() {
  section "SECURITY"
  local patch=$(getprop ro.build.version.security_patch 2>/dev/null || echo "unknown")
  local bootlock=$(getprop ro.boot.flash.locked 2>/dev/null || echo "unknown")
  local verity=$(getprop ro.boot.veritymode 2>/dev/null || echo "unknown")
  local vbmeta=$(getprop ro.boot.vbmeta.device_state 2>/dev/null || echo "unknown")
  local su_path=$(which su 2>/dev/null || true)
  local magisk=$(ls /data/adb/magisk/ 2>/dev/null || true)

  echo -e "  Security patch: ${patch}"
  echo -e "  Bootloader: ${bootlock}"
  echo -e "  Verity: ${verity}"
  echo -e "  VBMeta: ${vbmeta}"
  if [ -n "$su_path" ]; then echo -e "  Root: Present at ${su_path}"
  else echo -e "  Root: Not found"; fi
  [ -n "$magisk" ] && echo -e "  Magisk: Present" || echo -e "  Magisk: Not found"
}

# ─── CLEANUP ───
cleanup_check() {
  section "CLEANUP SUGGESTIONS"
  local found=0
  for dir in /root/.gradle/caches /root/.npm /data/data/com.termux/cache; do
    local s=$(du -sh "$dir" 2>/dev/null | awk '{print $1}')
    [ -n "$s" ] && echo -e "  ${s}B — $dir" && found=$((found + 1))
  done
  [ $found -eq 0 ] && pass "Nothing to clean"
}

# ─── SCORE ───
health_score() {
  section "DEVICE HEALTH SCORE"
  local score=100

  local faulty=0
  while IFS= read -r z; do
    local t=$(cat "$z/temp" 2>/dev/null || echo "0")
    [ "$t" -lt -20000 ] || [ "$t" -gt 120000 ] && faulty=$((faulty + 1))
  done < <(find /sys/class/thermal -maxdepth 1 -name "thermal_zone*" 2>/dev/null || true)
  [ $faulty -gt 0 ] && score=$((score - faulty * 5))

  local avail=$(awk '/MemAvailable/{print $2}' /proc/meminfo 2>/dev/null || echo "0")
  [ "$avail" -lt 500000 ] && score=$((score - 15))
  [ "$avail" -lt 1000000 ] && score=$((score - 10))

  local cma=$(awk '/CmaFree/{print $2}' /proc/meminfo 2>/dev/null || echo "999999")
  [ "$cma" -lt 30000 ] && score=$((score - 10))

  local app_count=$(timeout 5 pm list packages 2>/dev/null | wc -l) || app_count=0
  [ "$app_count" -gt 350 ] && score=$((score - 10))
  [ "$app_count" -gt 300 ] && score=$((score - 5))

  local patch=$(getprop ro.build.version.security_patch 2>/dev/null || echo "unknown")
  [ -n "$patch" ] && [ "$patch" \< "2024-01-01" ] && score=$((score - 10))

  [ $score -lt 0 ] && score=0
  echo ""
  if [ $score -ge 70 ]; then echo -e "  ${GREEN}Score: ${score}/100 — Good${NC}"
  elif [ $score -ge 40 ]; then echo -e "  ${YELLOW}Score: ${score}/100 — Fair${NC}"
  else echo -e "  ${RED}Score: ${score}/100 — Poor${NC}"; fi
  echo ""
}

# ─── MAIN ───
case "$MODE" in
  all)
    section "ANDRO-DIAG — FULL SYSTEM REPORT"
    echo -e "  $(date) | $(getprop ro.product.model 2>/dev/null || echo "device") | Android $(getprop ro.build.version.release 2>/dev/null || echo "?")"
    echo -e "  Kernel: $(uname -r 2>/dev/null) | Uptime: $(uptime 2>/dev/null)"
    echo -e "  Load: $(cat /proc/loadavg 2>/dev/null)"
    thermal_check || true
    memory_check || true
    storage_check || true
    boot_check || true
    security_check || true
    health_score || true
    ;;
  thermal)   thermal_check ;;
  memory)    memory_check ;;
  storage)   storage_check ;;
  boot)      boot_check ;;
  apps)      apps_check ;;
  network)   network_check ;;
  camera)    camera_check ;;
  security)  security_check ;;
  cleanup)   cleanup_check ;;
  score)     health_score ;;
  *)         echo "Unknown: $MODE"; usage ;;
esac
