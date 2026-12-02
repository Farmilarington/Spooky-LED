#!/bin/sh
# Spooky LED — OpenWrt / ZMS / Steer. AI-assisted; см. README.
# Не меняет VPN, firewall, маршрутизацию, Wi-Fi или ZMS.
# Все параметры — в /etc/spooky-led.conf (или SPOOKY_CONF для ручного запуска).
set -f
CONF=${SPOOKY_CONF:-/etc/spooky-led.conf}
[ -r "$CONF" ] || { echo "Missing config: $CONF" >&2; exit 1; }
. "$CONF"
LED_ROOT=${SPOOKY_LED_ROOT:-/sys/class/leds}
B=$LED_ROOT/$BLUE_LED
Y=$LED_ROOT/$ORANGE_LED
RED_LED=${RED_LED:-}
R=''
[ -z "$RED_LED" ] || R=$LED_ROOT/$RED_LED
EVENT_FILE=${SPOOKY_TEST_EVENT:-/tmp/spooky-controller-test.event}
log() { logger -t spooky-controller-test "$*" || :; echo "$*" >&2 || :; return 0; }
field() { printf '%s\n' "$1" | jsonfilter -e "$2" 2>/dev/null; }
call() { ubus -t "$UBUS_TIMEOUT" call zapret-manager "$1" 2>/dev/null; }
# Read-only hardware discovery. Do not select radio, Ethernet or USB LEDs.
safe_name() {
    case "$1" in ''|[!A-Za-z0-9_]*|*[!A-Za-z0-9_.:@-]*) return 1;; esac
    [ "${#1}" -le 64 ]
}
channel_ok() {
    local m
    safe_name "$1" || return 1
    [ -r "$LED_ROOT/$1/trigger" ] && [ -r "$LED_ROOT/$1/brightness" ] || return 1
    m=$(cat "$LED_ROOT/$1/max_brightness" 2>/dev/null) || return 1
    case "$m" in ''|*[!0-9]*) return 1;; esac
    [ "$m" -gt 0 ] 2>/dev/null
}
has_trigger() {
    local t
    t=$(cat "$1/trigger" 2>/dev/null) || return 1
    t=$(printf '%s' "$t" | tr '[]' '  ')
    case " $t " in *" $2 "*) return 0;; *) return 1;; esac
}
list_leds() (
    set +f
    printf 'NAME\tMAX\tTRIGGERS\n'
    for d in "$LED_ROOT"/*; do
        [ -d "$d" ] || continue
        name=${d##*/}
        channel_ok "$name" || continue
        printf '%s\t%s\t%s\n' "$name" "$(cat "$d/max_brightness")" "$(cat "$d/trigger")"
    done
)
detect_leds() (
    set +f
    blue='' orange='' bc=0 oc=0
    for d in "$LED_ROOT"/*; do
        [ -d "$d" ] || continue
        name=${d##*/}
        channel_ok "$name" || continue
        case "$name" in
            blue:status|blue:system|blue:power|*:blue:status|*:blue:system|*:blue:power)
                blue=$name; bc=$((bc+1));;
            yellow:status|orange:status|amber:status|yellow:system|orange:system|amber:system|*:yellow:status|*:orange:status|*:amber:status|*:yellow:system|*:orange:system|*:amber:system)
                orange=$name; oc=$((oc+1));;
        esac
    done
    if [ "$bc" = 1 ] && [ "$oc" = 1 ] && [ "$blue" != "$orange" ]; then
        printf 'BLUE_LED=%s\nORANGE_LED=%s\n' "$blue" "$orange"
    else
        printf '%s\n' 'No unique status LED pair found. Use spooky-led leds and choose manually.' >&2
        return 1
    fi
)
# Report trigger requirements for an individual channel. No writes.
effect_supported() {
    local led="$1" eff="$2" both="$3" need
    case "$eff" in
        steady|off) need=none;;
        heartbeat) if [ "$both" = yes ]; then need=pattern; else need=heartbeat; fi;;
        breath|wave|double|triple|pulse|alternate|custom|morse) need=pattern;;
        slow|fast|timer) need=timer;;
        netdev) need=netdev;;
        wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt) need="$WIFI_PHY${eff#wifi-}";;
        activity) need=activity;;
        *) return 1;;
    esac
    has_trigger "$led" none && has_trigger "$led" "$need"
}
# Named binary masks in blue/yellow/red order; the third channel is opt-in.
color_mask() {
    case "$1" in
        off) MASK=000; COUNT=0;;
        blue) MASK=100; COUNT=1;;
        orange) MASK=010; COUNT=1;;
        white) MASK=110; COUNT=2;;
        red) MASK=001; COUNT=1;;
        pink) MASK=101; COUNT=2;;
        fire) MASK=011; COUNT=2;;
        rose) MASK=111; COUNT=3;;
        *) return 1;;
    esac
    case "$MASK" in ??1) [ -n "$R" ] || return 1;; esac
    # Preserve the legacy blue/orange alternate; no implied red alternation.
    if [ "$2" = alternate ]; then
        case "$1" in blue|orange|white|off) :;; *) return 1;; esac
    fi
}
pair_supported() {
    local color="$1" eff="$2" both=no
    color_mask "$color" "$eff" || return 1
    case "$eff" in steady|heartbeat|breath|wave|slow|fast|double|triple|pulse|alternate|custom|morse|timer|netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity|off) :;; *) return 1;; esac
    has_trigger "$B" none && has_trigger "$Y" none || return 1
    if [ -n "$R" ]; then has_trigger "$R" none || return 1; fi
    if [ "$color" = off ] || [ "$eff" = off ]; then return 0; fi
    if [ "$eff" = alternate ]; then
        effect_supported "$B" "$eff" yes && effect_supported "$Y" "$eff" yes
        return $?
    fi
    [ "$COUNT" -lt 2 ] || both=yes
    case "$MASK" in 1??) effect_supported "$B" "$eff" "$both" || return 1;; esac
    case "$MASK" in ?1?) effect_supported "$Y" "$eff" "$both" || return 1;; esac
    case "$MASK" in ??1) effect_supported "$R" "$eff" "$both" || return 1;; esac
    return 0
}
doctor() {
    local p c e bad=0
    printf 'Monitoring mode: %s\n' "${MONITOR_MODE:-zms}"
    printf 'Configured channels: %s / %s\n' "$BLUE_LED" "$ORANGE_LED"
    if [ -n "$RED_LED" ]; then printf 'Optional red channel: %s\n' "$RED_LED"; fi
    if ! init_leds; then
        printf '%s\n' 'FAIL: configured LED channels missing, invalid or identical.'
        return 1
    fi
    printf 'Brightness limits: %s / %s\n' "$BM" "$YM"
    [ "$BM" -gt 1 ] && [ "$YM" -gt 1 ] || printf '%s\n' 'NOTE: breathing uses a pulse wave on binary channels.'
    engine_prepare || return 1
    printf 'Engine: %s / Sync available: %s\n' "$ENGINE" "$SOFT"
    for p in NORMAL TESTING ERROR UNKNOWN STRATEGY SSH INTERNET CPU THERMAL SECURITY DEVICE UPDATE; do
        eval "c=\${${p}_COLOR-}; e=\${${p}_EFFECT-}"
        if choose_backend "$c" "$e"; then
            printf 'OK   %s: %s / %s (%s)\n' "$p" "$c" "$e" "$CHOSEN"
        else
            printf 'WARN %s: %s / %s (missing trigger or invalid effect)\n' "$p" "$c" "$e"
            bad=1
        fi
    done
    if [ "${MONITOR_MODE:-zms}" = zms ]; then
        if command -v ubus >/dev/null && command -v jsonfilter >/dev/null && ubus -t 3 list zapret-manager 2>/dev/null | grep -qx zapret-manager; then
            printf '%s\n' 'OK   ZMS object available (not a VPN traffic test).'
        else
            printf '%s\n' 'WARN ZMS API unavailable; consider MONITOR_MODE=standalone.'
            bad=1
        fi
    fi
    return "$bad"
}

# Только физические LED, указанные в конфиге.
init_leds() {
    channel_ok "$BLUE_LED" && channel_ok "$ORANGE_LED" || return 1
    BM=$(cat "$B/max_brightness") || return 1
    YM=$(cat "$Y/max_brightness") || return 1
    [ "$B" != "$Y" ] && [ "$BM" -gt 0 ] && [ "$YM" -gt 0 ] || return 1
    RM=0
    if [ -n "$R" ]; then
        [ "$RED_LED" != "$BLUE_LED" ] && [ "$RED_LED" != "$ORANGE_LED" ] && channel_ok "$RED_LED" || return 1
        RM=$(cat "$R/max_brightness") || return 1
        [ "$RM" = 1 ] && [ "$BM" = 1 ] && [ "$YM" = 1 ] || return 1
        has_trigger "$R" none || return 1
    fi
    return 0
}
# Mandatory startup checks, independent of optional triggers and ZMS readiness.
startup_check() {
    init_leds || { echo 'Invalid or missing LED channels (optional red requires three distinct binary LEDs).' >&2; return 1; }
    has_trigger "$B" none && has_trigger "$Y" none || { echo 'Both LED channels must support the none trigger.' >&2; return 1; }
    bounded "$POLL_SECONDS" 1 3600 && bounded "$UNKNOWN_AFTER" 1 100 && bounded "$UBUS_TIMEOUT" 1 300 || {
        echo 'Invalid polling, timeout or retry setting.' >&2; return 1;
    }
    case "${MONITOR_MODE:-zms}" in zms|standalone) :;; *) echo 'Invalid MONITOR_MODE.' >&2; return 1;; esac
    case "$PRIORITY" in error|testing) :;; *) echo 'Invalid PRIORITY.' >&2; return 1;; esac
    case "$REQUIRE_VPN" in 0|1) :;; *) echo 'Invalid REQUIRE_VPN.' >&2; return 1;; esac
}

# Mi Router 4: builtin printf returned 1 for sysfs writes under procd,
# while builtin echo and external BusyBox printf returned 0.
# Use echo for ordinary values; preserve arbitrary strings literally.
led_write() {
    case "$2" in
        -*|*\\*|'') busybox printf '%s\n' "$2" > "$1";;
        *) echo "$2" > "$1";;
    esac
}
reset_led() {
    led_write "$1/trigger" none && led_write "$1/brightness" 0
}
reset_both() { local rc=0; reset_led "$B" || rc=1; reset_led "$Y" || rc=1; if [ -n "$R" ]; then reset_led "$R" || rc=1; fi; return "$rc"; }
# Linux pattern: пары яркость/мс. Нулевая длительность создаёт резкий переход.
# Встроенные триггеры работают независимо от задержек ubus.
pattern_raw() {
    led_write "$1/trigger" pattern &&
    led_write "$1/repeat" -1 &&
    led_write "$1/pattern" "$2"
}
steps() {
    local led="$1" max="$2" p='' v d
    shift 2
    [ "$#" -ge 4 ] && [ $(( $# % 2 )) -eq 0 ] || return 1
    while [ "$#" -gt 0 ]; do
        case "$1" in 0) v=0;; 1) v=$max;; *) return 1;; esac
        d=$2
        case "$d" in ''|*[!0-9]*) return 1;; esac
        [ "$d" -gt 0 ] || return 1
        p="$p $v $d $v 0"
        shift 2
    done
    pattern_raw "$led" "${p# }"
}
timer() {
    led_write "$1/trigger" timer &&
    led_write "$1/delay_on" "$2" &&
    led_write "$1/delay_off" "$3"
}
# Одна LED; белый режим вызывает эту функцию для обоих каналов.
effect_one() {
    local led="$1" max="$2" eff="$3" sync="$4"
    case "$eff" in
        steady) led_write "$led/brightness" "$max";;
        off) :;;
        heartbeat)
            if [ "$sync" = yes ]; then
                steps "$led" "$max" 1 120 0 180 1 120 0 1100
            else led_write "$led/trigger" heartbeat; fi;;
        breath)
            if [ "$sync" = binary ] || [ "$max" -eq 1 ]; then
                steps "$led" "$max" $WAVE_STEPS
            else
                pattern_raw "$led" "0 $BREATH_MS $max $BREATH_MS"
            fi;;
        wave) steps "$led" "$max" $WAVE_STEPS;;
        slow) timer "$led" "$SLOW_ON_MS" "$SLOW_OFF_MS";;
        fast) timer "$led" "$FAST_ON_MS" "$FAST_OFF_MS";;
        timer) timer "$led" "$TIMER_ON_MS" "$TIMER_OFF_MS";;
        double) steps "$led" "$max" 1 120 0 160 1 120 0 1200;;
        triple) steps "$led" "$max" 1 120 0 160 1 120 0 160 1 120 0 1400;;
        pulse) steps "$led" "$max" 1 100 0 2400;;
        custom) steps "$led" "$max" $CUSTOM_STEPS;;
        morse) # SOS: ... --- ... (демонстрация)
            steps "$led" "$max" 1 120 0 120 1 120 0 120 1 120 0 360 \
                1 360 0 120 1 360 0 120 1 360 0 360 \
                1 120 0 120 1 120 0 120 1 120 0 840;;
        netdev)
            led_write "$led/trigger" netdev &&
            led_write "$led/device_name" "$NETDEV" &&
            led_write "$led/link" 1 && led_write "$led/rx" 1 && led_write "$led/tx" 1;;
        wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt)
            led_write "$led/trigger" "$WIFI_PHY${eff#wifi-}";;
        activity) led_write "$led/trigger" activity;;
        *) return 1;;
    esac
}
kernel_apply() {
    local color="$1" eff="$2" sync=no
    pair_supported "$color" "$eff" || return 1
    reset_both || return 1
    if [ "$color" = off ] || [ "$eff" = off ]; then return 0; fi
    if [ "$eff" = alternate ]; then
        steps "$B" "$BM" 1 600 0 600 &&
        steps "$Y" "$YM" 0 600 1 600
        return $?
    fi
    [ "$COUNT" -lt 2 ] || sync=yes
    if [ "$eff" = breath ] && [ "$COUNT" -gt 1 ] && { [ "$BM" = 1 ] || [ "$YM" = 1 ] || [ "$RM" = 1 ]; }; then
        sync=binary
    fi
    case "$MASK" in 1??) effect_one "$B" "$BM" "$eff" "$sync" || return 1;; esac
    case "$MASK" in ?1?) effect_one "$Y" "$YM" "$eff" "$sync" || return 1;; esac
    case "$MASK" in ??1) effect_one "$R" "$RM" "$eff" "$sync" || return 1;; esac
    return 0
}

# Experimental opt-in backend. This copy is never installed by install.sh.
ENGINE=${ENGINE:-kernel}
DELAY=${SPOOKY_TEST_SLEEP:-/usr/libexec/sleep-coreutils}
LOCK=${SPOOKY_TEST_LOCK:-/tmp/spooky-sync-test.lock}
POLLS=${SPOOKY_TEST_POLLS:-60}
OWNER=$$
WORKER=''; OWNED=0; STOP_REQUEST=0; SOFT=no
engine_prepare() {
    case "$ENGINE" in kernel|auto|sync) :;; *) echo 'Invalid ENGINE' >&2; return 1;; esac
    SOFT=no
    if [ "$ENGINE" != kernel ] && [ "$BM" = 1 ] && [ "$YM" = 1 ] &&
       [ -x "$DELAY" ] && "$DELAY" 0.01; then SOFT=yes; fi
    if [ "$ENGINE" = sync ] && [ "$SOFT" != yes ]; then
        echo 'Sync requires binary channels and a working fractional sleep helper' >&2; return 1
    fi
    return 0
}
sync_sequence() {
    SEQ=''
    case "$1" in
        heartbeat) SEQ='1 120 0 180 1 120 0 1100';;
        wave|breath) SEQ=$WAVE_STEPS;;
        slow) SEQ="1 $SLOW_ON_MS 0 $SLOW_OFF_MS";;
        fast) SEQ="1 $FAST_ON_MS 0 $FAST_OFF_MS";;
        timer) SEQ="1 $TIMER_ON_MS 0 $TIMER_OFF_MS";;
        double) SEQ='1 120 0 160 1 120 0 1200';;
        triple) SEQ='1 120 0 160 1 120 0 160 1 120 0 1400';;
        pulse) SEQ='1 100 0 2400';;
        alternate) SEQ='1 600 0 600';;
        custom) SEQ=$CUSTOM_STEPS;;
        morse) SEQ='1 120 0 120 1 120 0 120 1 120 0 360 1 360 0 120 1 360 0 120 1 360 0 360 1 120 0 120 1 120 0 120 1 120 0 840';;
        *) return 1;;
    esac
    set -- $SEQ
    [ "$#" -ge 4 ] && [ "$#" -le 128 ] && [ $(( $# % 2 )) = 0 ] || return 1
    while [ "$#" -gt 0 ]; do
        case "$1" in 0|1) :;; *) return 1;; esac
        bounded "$2" 1 60000 || return 1
        shift 2
    done
}
choose_backend() {
    CHOSEN=''
    color_mask "$1" "$2" || return 1
    if [ "$1" = off ] || [ "$2" = off ] || [ "$2" = steady ]; then
        pair_supported "$1" "$2" || return 1
        CHOSEN=kernel; return 0
    fi
    if [ "$ENGINE" = kernel ]; then
        pair_supported "$1" "$2" || return 1
        CHOSEN=kernel; return 0
    fi
    if sync_sequence "$2"; then
        if [ "$ENGINE" = auto ] && [ "$COUNT" -eq 1 ] && [ "$2" != alternate ] && pair_supported "$1" "$2"; then
            CHOSEN=kernel; return 0
        fi
        [ "$SOFT" = yes ] || return 1
        CHOSEN=sync; return 0
    fi
    # Native traffic triggers cannot be emulated by this experimental worker.
    case "$2" in netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity)
        [ "$ENGINE" = auto ] && pair_supported "$1" "$2" || return 1
        CHOSEN=kernel; return 0;;
    esac
    return 1
}
worker_loop() {
    # Never inherit parent cleanup or remove its lock.
    trap - EXIT
    trap 'exit 1' TERM INT HUP
    local color="$1" effect="$2" sequence="$3" v ms bv yv rv chunk duration
    color_mask "$color" "$effect" || return 1
    while :; do
        set -- $sequence
        while [ "$#" -gt 0 ]; do
            [ ! -e "$LOCK/stop" ] || return 0
            kill -0 "$OWNER" 2>/dev/null || { log "Sync worker lost owner"; reset_both; return 1; }
            v=$1; ms=$2; bv=0; yv=0; rv=0
            if [ "$effect" = alternate ]; then bv=$v; yv=$((1-v))
            else
                case "$MASK" in 1??) bv=$v;; esac
                case "$MASK" in ?1?) yv=$v;; esac
                case "$MASK" in ??1) rv=$v;; esac
            fi
            led_write "$B/brightness" "$bv" && led_write "$Y/brightness" "$yv" || return 1
            if [ -n "$R" ]; then led_write "$R/brightness" "$rv" || return 1; fi
            # Bound the individual sleep so normal cooperative stop is responsive.
            while [ "$ms" -gt 0 ]; do
                [ ! -e "$LOCK/stop" ] || return 0
                kill -0 "$OWNER" 2>/dev/null || { reset_both; return 1; }
                chunk=$ms; [ "$chunk" -le 500 ] || chunk=500
                duration=$(printf '%d.%03d' "$((chunk/1000))" "$((chunk%1000))")
                "$DELAY" "$duration" || return 1
                ms=$((ms-chunk))
            done
            shift 2
        done
    done
}
stop_worker() {
    [ -n "$WORKER" ] || return 0
    : > "$LOCK/stop" || return 1
    local rc=0
    while :; do
        wait "$WORKER"; rc=$?
        kill -0 "$WORKER" 2>/dev/null || break
    done
    WORKER=''
    rm -f "$LOCK/stop" || return 1
    [ "$rc" = 0 ]
}
candidate_cleanup() {
    local rc=$?
    trap - EXIT
    trap '' TERM INT HUP
    if [ "$OWNED" = 1 ]; then
        stop_worker || rc=1
        reset_both || rc=1
        rm -f "$LOCK/stop"
        rmdir "$LOCK" || rc=1
    fi
    exit "$rc"
}
apply() {
    choose_backend "$1" "$2" || { log "unavailable effect: $1/$2"; stop_worker || :; reset_both || :; return 1; }
    stop_worker || return 1
    [ "$STOP_REQUEST" = 0 ] || return 1
    if [ "$CHOSEN" = kernel ]; then kernel_apply "$1" "$2" || return 1
    else
        reset_both || return 1
        worker_loop "$1" "$2" "$SEQ" & WORKER=$!
    fi
    log "backend=$CHOSEN color=$1 effect=$2"
}

profile() {
    case "$1" in
        normal) apply "$NORMAL_COLOR" "$NORMAL_EFFECT";;
        testing) apply "$TESTING_COLOR" "$TESTING_EFFECT";;
        error) apply "$ERROR_COLOR" "$ERROR_EFFECT";;
        unknown) apply "$UNKNOWN_COLOR" "$UNKNOWN_EFFECT";;
        night) apply off off;;
        strategy) apply "$STRATEGY_COLOR" "$STRATEGY_EFFECT";;
        ssh) apply "$SSH_COLOR" "$SSH_EFFECT";;
        internet) apply "$INTERNET_COLOR" "$INTERNET_EFFECT";;
        cpu) apply "$CPU_COLOR" "$CPU_EFFECT";;
        thermal) apply "$THERMAL_COLOR" "$THERMAL_EFFECT";;
        security) apply "$SECURITY_COLOR" "$SECURITY_EFFECT";;
        device) apply "$DEVICE_COLOR" "$DEVICE_EFFECT";;
        update) apply "$UPDATE_COLOR" "$UPDATE_EFFECT";;
        *) return 1;;
    esac
}
# Один запрос на каждый метод; сначала проверяем код выхода ubus.
# Не принимаем пустой JSON за отказ VPN. Не выводим JSON/подписки в журнал.
read_state() {
    local h s v u f z t sf fail=0
    MODE=unknown
    STRATEGY=''
    case "${MONITOR_MODE:-zms}" in
        standalone) MODE=normal; return 0;;
        zms) :;;
        *) return 1;;
    esac
    h=$(call health) || return 1
    s=$(field "$h" '@.dots.steer')
    case "$s" in 1) :;; 0|2|3|4) fail=1;; *) return 1;; esac
    sf=$(field "$h" '@.steer_fail')
    case "$sf" in true|1) fail=1;; esac
    if [ "$fail" -eq 0 ] && [ "$REQUIRE_VPN" = 1 ]; then
        v=$(call steer_status) || return 1
        u=$(field "$v" '@.main_vpn.state.up')
        f=$(field "$v" '@.main_vpn.state.failed')
        case "$u:$f" in true:false|1:0) :;; false:*|0:*|*:true|*:1) fail=1;; *) return 1;; esac
    fi
    if [ "$fail" -eq 1 ] && [ "$PRIORITY" != testing ]; then MODE=error; return 0; fi
    if ! z=$(call status); then
        if [ "$fail" -eq 1 ]; then MODE=error; return 0; fi
        return 1
    fi
    t=$(field "$z" '@.testing')
    STRATEGY=$(field "$z" '@.strategy')
    case "$t" in
        true|1) MODE=testing;;
        false|0) if [ "$fail" -eq 1 ]; then MODE=error; else MODE=normal; fi;;
        *) if [ "$fail" -eq 1 ]; then MODE=error; else return 1; fi;;
    esac
}
night_now() {
    local n
    [ -n "$NIGHT_START" ] && [ -n "$NIGHT_END" ] || return 1
    [ "$NIGHT_START" != "$NIGHT_END" ] || return 1
    n=$(date +%H:%M)
    if [ "$NIGHT_START" \< "$NIGHT_END" ]; then
        [ "$n" = "$NIGHT_START" ] || { [ "$n" \> "$NIGHT_START" ] && [ "$n" \< "$NIGHT_END" ]; }
    else
        [ "$n" = "$NIGHT_START" ] || [ "$n" \> "$NIGHT_START" ] || [ "$n" \< "$NIGHT_END" ]
    fi
}
valid_event() {
    case "$1" in strategy|ssh|internet|cpu|thermal|security|device|update) return 0;; *) return 1;; esac
}
set_event() {
    local name="$1" seconds="$2" now
    valid_event "$name" || return 1
    bounded "$seconds" 1 86400 || return 1
    now=$(date +%s) || return 1
    # mktemp + rename; содержимое не исполняется.
    local tmp
    tmp=$(mktemp /tmp/spooky-led.event.XXXXXX) || return 1
    echo "$name $((now+seconds))" > "$tmp" && mv -f "$tmp" "$EVENT_FILE" || { rm -f "$tmp"; return 1; }
}
active_event() {
    local name until now
    [ -r "$EVENT_FILE" ] || return 1
    read -r name until < "$EVENT_FILE" || return 1
    valid_event "$name" || return 1
    case "$until" in ''|*[!0-9]*) return 1;; esac
    now=$(date +%s) || return 1
    [ "$until" -gt "$now" ] || return 1
    printf '%s\n' "$name"
}
# Optional automatic detectors. State is held in memory, never logged with client IDs.
cpu_prev=''; cpu_hot=0; cpu_pct='unknown'
thermal_hot=0; thermal_c='unknown'
leases_prev=''; leases_ready=0; device_until=0
internet_bad=0; internet_fail=0; internet_good=0; internet_next=0
internet_status=unknown
ipv4_ok() {
    case "$1" in ''|*[!0-9.]*) return 1;; esac
    [ "${#1}" -le 15 ] || return 1
    printf '%s\n' "$1" | awk -F. 'NF==4 { for(i=1;i<=4;i++) if($i !~ /^[0-9]+$/ || length($i)>3 || $i>255 || (length($i)>1 && substr($i,1,1)=="0")) exit 1; ok=1 } END { if(!ok) exit 1 }'
}
bounded() {
    case "$1" in ''|*[!0-9]*) return 1;; esac
    [ "${#1}" -le 6 ] || return 1
    case "$1" in 0|[1-9]*) :;; *) return 1;; esac
    [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}
cpu_sample() {
    local sample pct
    sample=$(awk '$1=="cpu" && NF>=5 {t=0;for(i=2;i<=9 && i<=NF;i++) {if($i !~ /^[0-9]+$/)exit 1;t+=$i} printf "%.0f %.0f\n",t,$5+($6+0);ok=1;exit} END {if(!ok)exit 1}' "${SPOOKY_PROC_STAT:-/proc/stat}" 2>/dev/null) || { cpu_prev='';cpu_hot=0;cpu_pct=unknown;return; }
    if [ -n "$cpu_prev" ]; then
        pct=$(awk -v old="$cpu_prev" -v new="$sample" 'BEGIN{split(old,a," ");split(new,b," ");d=b[1]-a[1];i=b[2]-a[2];if(d<=0||i<0||i>d)exit 1;printf "%d\n",100*(d-i)/d}') || pct=unknown
        cpu_pct=$pct
        if [ "$pct" = unknown ]; then cpu_hot=0
        elif [ "$pct" -ge "$CPU_THRESHOLD" ]; then cpu_hot=1
        elif [ "$pct" -le $((CPU_THRESHOLD-5)) ]; then cpu_hot=0; fi
    fi
    cpu_prev=$sample
}
thermal_sample() {
    local t
    t=$(
        set +f
        for f in "${SPOOKY_THERMAL_ROOT:-/sys/class/thermal}"/thermal_zone*/temp; do
            [ -r "$f" ] && cat "$f" 2>/dev/null
        done | awk '/^-?[0-9]+$/ && $0>=-40000 && $0<=150000 {if(!n||$0>max)max=$0;n++} END{if(n)printf "%d\n",max/1000;else exit 1}'
    ) || t=unknown
    thermal_c=$t
    if [ "$t" = unknown ]; then thermal_hot=0
    elif [ "$t" -ge "$THERMAL_THRESHOLD" ]; then thermal_hot=1
    elif [ "$t" -le $((THERMAL_THRESHOLD-5)) ]; then thermal_hot=0; fi
}
device_sample() {
    local now="$1" current mac
    current=$(awk -v now="$now" 'NF>=4 && $1~/^[0-9]+$/ && ($1==0||$1>now) {m=tolower($2);n=split(m,a,":");if(n!=6)next;for(i=1;i<=6;i++)if(a[i]!~/^[0-9a-f][0-9a-f]$/)next;print m}' "${SPOOKY_DHCP_LEASES:-/tmp/dhcp.leases}" 2>/dev/null) || { leases_ready=0;leases_prev='';device_until=0;return; }
    current=$(printf '%s\n' "$current" | sort -u)
    if [ "$leases_ready" = 1 ]; then
        for mac in $current; do
            if ! printf '%s\n' "$leases_prev" | grep -Fxq "$mac"; then
                device_until=$((now+DEVICE_ALERT_SECONDS))
                break
            fi
        done
    fi
    leases_prev=$current; leases_ready=1
}
internet_sample() {
    local now="$1"
    [ "$now" -ge "$internet_next" ] || return 0
    internet_next=$((now+INTERNET_INTERVAL))
    if ! command -v ping >/dev/null || ! ipv4_ok "$INTERNET_TARGET"; then
        internet_status=unknown;internet_bad=0;internet_fail=0;internet_good=0;return
    fi
    if ping -c 1 -W 2 "$INTERNET_TARGET" >/dev/null 2>&1; then
        internet_fail=0
        [ "$internet_good" -ge "$INTERNET_FAILURES" ] || internet_good=$((internet_good+1))
        if [ "$internet_good" -ge "$INTERNET_FAILURES" ]; then internet_bad=0;internet_status=reachable;fi
    else
        internet_good=0
        [ "$internet_fail" -ge "$INTERNET_FAILURES" ] || internet_fail=$((internet_fail+1))
        if [ "$internet_fail" -ge "$INTERNET_FAILURES" ]; then internet_bad=1;internet_status=unreachable;fi
    fi
}
detector_poll() {
    local now="$1"
    [ "${DETECT_CPU:-0}" != 1 ] || { bounded "${CPU_THRESHOLD:-85}" 10 100 && CPU_THRESHOLD=${CPU_THRESHOLD:-85} && cpu_sample; }
    [ "${DETECT_THERMAL:-0}" != 1 ] || { bounded "${THERMAL_THRESHOLD:-80}" 30 120 && THERMAL_THRESHOLD=${THERMAL_THRESHOLD:-80} && thermal_sample; }
    [ "${DETECT_DEVICE:-0}" != 1 ] || { bounded "${DEVICE_ALERT_SECONDS:-30}" 1 3600 && DEVICE_ALERT_SECONDS=${DEVICE_ALERT_SECONDS:-30} && device_sample "$now"; }
    [ "${DETECT_INTERNET:-0}" != 1 ] || {
        INTERNET_TARGET=${INTERNET_TARGET:-1.1.1.1}
        INTERNET_INTERVAL=${INTERNET_INTERVAL:-30}
        INTERNET_FAILURES=${INTERNET_FAILURES:-2}
        if bounded "$INTERNET_INTERVAL" 10 3600 && bounded "$INTERNET_FAILURES" 1 10; then internet_sample "$now";fi
    }
    return 0
}
detector_mode() {
    local now="$1"
    if [ "${DETECT_THERMAL:-0}" = 1 ] && [ "$thermal_hot" = 1 ]; then printf '%s\n' thermal
    elif [ "${DETECT_INTERNET:-0}" = 1 ] && [ "$internet_bad" = 1 ]; then printf '%s\n' internet
    elif [ "${DETECT_CPU:-0}" = 1 ] && [ "$cpu_hot" = 1 ]; then printf '%s\n' cpu
    elif [ "${DETECT_DEVICE:-0}" = 1 ] && [ "$now" -lt "$device_until" ]; then printf '%s\n' device
    else return 1;fi
}

run() {
    local old='' misses=0 last_strategy='' event now
    startup_check || { log 'Startup validation failed; run spooky-led doctor'; return 1; }
    engine_prepare && bounded "$POLLS" 1 120 || return 1
    umask 077
    trap 'STOP_REQUEST=1' TERM INT HUP
    trap candidate_cleanup EXIT
    mkdir "$LOCK" 2>/dev/null || { echo 'Experiment already running or stale lock' >&2; return 1; }
    OWNED=1
    local rounds=0
    # До первого корректного ответа не показываем ложную норму.
    profile unknown || { reset_both || return 1; log 'Unknown profile unsupported; LEDs off'; }
    old=unknown
    while [ "$STOP_REQUEST" = 0 ] && [ "$rounds" -lt "$POLLS" ]; do
        rounds=$((rounds+1))
        if [ -n "$WORKER" ] && ! kill -0 "$WORKER" 2>/dev/null; then
            stop_worker || :
            log 'Sync worker exited unexpectedly; stopping candidate'
            return 1
        fi
        if read_state; then
            misses=0
            if [ "$MODE" = normal ]; then
                if [ "$STRATEGY_ALERT_SECONDS" -gt 0 ] && [ -n "$last_strategy" ] &&
                   [ -n "$STRATEGY" ] && [ "$STRATEGY" != "$last_strategy" ]; then
                    set_event strategy "$STRATEGY_ALERT_SECONDS" || :
                fi
                [ -z "$STRATEGY" ] || last_strategy=$STRATEGY
                now=$(date +%s)
                detector_poll "$now"
                if event=$(detector_mode "$now"); then MODE=$event
                elif event=$(active_event); then MODE=$event
                elif night_now; then MODE=night; fi
            fi
        else
            misses=$((misses+1))
            if [ "$misses" -lt "$UNKNOWN_AFTER" ]; then sleep "$POLL_SECONDS"; continue; fi
            MODE=unknown
        fi
        [ "$STOP_REQUEST" = 0 ] || break
        if [ "$MODE" != "$old" ]; then
            if profile "$MODE"; then
                log "mode=$MODE"; old=$MODE
            else
                # Неподдерживаемый триггер: гасим LED, не показываем ложную норму.
                stop_worker || return 1
                reset_both || return 1
                log "effect failed for mode=$MODE; LEDs off"
                old=$MODE
            fi
        fi
        sleep "$POLL_SECONDS"
    done
    return 0
}
case "${1:-run}" in
    run) run;;
    show) echo "Candidate: use run and event; show is disabled" >&2; exit 2;;
    leds) list_leds;;
    detect) detect_leds;;
    doctor) doctor;;
    check) startup_check && engine_prepare;;
    state) if read_state; then printf '%s\n' "$MODE"; else printf 'unknown\n'; exit 1; fi;;
    event) set_event "${2:-}" "${3:-30}";;
    clear-event) rm -f "$EVENT_FILE";;
    *) echo 'Usage: spooky-led {run|state|leds|detect|doctor|check|event NAME [SECONDS]|clear-event}' >&2; exit 2;;
esac
