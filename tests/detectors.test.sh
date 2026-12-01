#!/bin/sh
set -eu
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
export SPOOKY_CONF="$PWD/spooky-led.conf"
export SPOOKY_PROC_STAT="$TMP/stat"
export SPOOKY_THERMAL_ROOT="$TMP/thermal"
export SPOOKY_DHCP_LEASES="$TMP/leases"
# Source only functions, no controller dispatch or LED writes.
sed '/^case "${1:-run}" in/,$d' spooky-led.sh > "$TMP/functions"
. "$TMP/functions"
mkdir -p "$SPOOKY_THERMAL_ROOT/thermal_zone0" "$TMP/bin"
printf '#!/bin/sh\nexit "${MOCK_PING:-0}"\n' > "$TMP/bin/ping"
chmod +x "$TMP/bin/ping"
export PATH="$TMP/bin:$PATH"
export MOCK_PING=1
DETECT_CPU=1; DETECT_THERMAL=1; DETECT_DEVICE=1; DETECT_INTERNET=1
printf 'cpu 10 0 0 90 0 0 0 0\n' > "$SPOOKY_PROC_STAT"
printf '60000\n' > "$SPOOKY_THERMAL_ROOT/thermal_zone0/temp"
printf '0 aa:bb:cc:dd:ee:01 192.168.1.2 x *\n' > "$SPOOKY_DHCP_LEASES"
detector_poll 100
if detector_mode 100; then exit 1; fi
printf 'cpu 100 0 0 100 0 0 0 0\n' > "$SPOOKY_PROC_STAT"
detector_poll 110
[ "$cpu_pct" = 90 ]
[ "$(detector_mode 110)" = cpu ]
printf '85000\n' > "$SPOOKY_THERMAL_ROOT/thermal_zone0/temp"
detector_poll 120
[ "$(detector_mode 120)" = thermal ]
printf '70000\n' > "$SPOOKY_THERMAL_ROOT/thermal_zone0/temp"
detector_poll 130
[ "$(detector_mode 130)" = internet ]
export MOCK_PING=0
printf 'cpu 100 0 0 200 0 0 0 0\n' > "$SPOOKY_PROC_STAT"
detector_poll 160
[ "$(detector_mode 160)" = internet ]
printf '0 aa:bb:cc:dd:ee:02 192.168.1.3 y *\n' >> "$SPOOKY_DHCP_LEASES"
detector_poll 190
[ "$(detector_mode 190)" = device ]
if detector_mode 220; then exit 1; fi
rm -f "$SPOOKY_DHCP_LEASES"
detector_poll 230
printf '0 aa:bb:cc:dd:ee:03 192.168.1.4 z *\n' > "$SPOOKY_DHCP_LEASES"
detector_poll 240
if detector_mode 240; then exit 1; fi
if ipv4_ok '1.2.3.999' || ipv4_ok '1.2.3.4;id'; then exit 1; fi
echo 'Automatic detector tests passed'
