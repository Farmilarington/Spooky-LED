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
EVENT_FILE=/tmp/spooky-led.event
log() { logger -t spooky-led "$*"; }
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
pair_supported() {
    local color="$1" eff="$2"
    case "$color" in blue|orange|white|off) :;; *) return 1;; esac
    case "$eff" in steady|heartbeat|breath|wave|slow|fast|double|triple|pulse|alternate|custom|morse|timer|netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity|off) :;; *) return 1;; esac
    # All effects reset both channels before applying.
    has_trigger "$B" none && has_trigger "$Y" none || return 1
    [ "$color" = off ] || [ "$eff" = off ] && return 0
    if [ "$eff" = alternate ] || [ "$color" = white ]; then
        effect_supported "$B" "$eff" yes && effect_supported "$Y" "$eff" yes
    elif [ "$color" = blue ]; then
        effect_supported "$B" "$eff" no
    else
        effect_supported "$Y" "$eff" no
    fi
}
doctor() {
    local p c e bad=0
    printf 'Monitoring mode: %s\n' "${MONITOR_MODE:-zms}"
    printf 'Configured channels: %s / %s\n' "$BLUE_LED" "$ORANGE_LED"
    if ! init_leds; then
        printf '%s\n' 'FAIL: LED pair missing, invalid or identical.'
        return 1
    fi
    printf 'Brightness limits: %s / %s\n' "$BM" "$YM"
    [ "$BM" -gt 1 ] && [ "$YM" -gt 1 ] || printf '%s\n' 'NOTE: breathing uses a pulse wave on binary channels.'
    for p in NORMAL TESTING ERROR UNKNOWN STRATEGY SSH INTERNET CPU THERMAL SECURITY DEVICE UPDATE; do
        eval "c=\${${p}_COLOR-}; e=\${${p}_EFFECT-}"
        if pair_supported "$c" "$e"; then
            printf 'OK   %s: %s / %s\n' "$p" "$c" "$e"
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
    [ "$B" != "$Y" ] && [ "$BM" -gt 0 ] && [ "$YM" -gt 0 ]
}
reset_led() {
    printf 'none\n' > "$1/trigger" && printf '0\n' > "$1/brightness"
}
reset_both() { reset_led "$B" && reset_led "$Y"; }
# Linux pattern: пары яркость/мс. Нулевая длительность создаёт резкий переход.
# Встроенные триггеры работают независимо от задержек ubus.
pattern_raw() {
    printf 'pattern\n' > "$1/trigger" &&
    printf '%s\n' -1 > "$1/repeat" &&
    printf '%s\n' "$2" > "$1/pattern"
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
    printf 'timer\n' > "$1/trigger" &&
    printf '%s\n' "$2" > "$1/delay_on" &&
    printf '%s\n' "$3" > "$1/delay_off"
}
# Одна LED; белый режим вызывает эту функцию для обоих каналов.
effect_one() {
    local led="$1" max="$2" eff="$3" sync="$4"
    case "$eff" in
        steady) printf '%s\n' "$max" > "$led/brightness";;
        off) :;;
        heartbeat)
            if [ "$sync" = yes ]; then
                steps "$led" "$max" 1 120 0 180 1 120 0 1100
            else printf 'heartbeat\n' > "$led/trigger"; fi;;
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
            printf 'netdev\n' > "$led/trigger" &&
            printf '%s\n' "$NETDEV" > "$led/device_name" &&
            printf '1\n' > "$led/link" && printf '1\n' > "$led/rx" && printf '1\n' > "$led/tx";;
        wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt)
            printf '%s%s\n' "$WIFI_PHY" "${eff#wifi-}" > "$led/trigger";;
        activity) printf 'activity\n' > "$led/trigger";;
        *) return 1;;
    esac
}
apply() {
    local color="$1" eff="$2" sync=yes
    reset_both || return 1
    if [ "$color" = off ] || [ "$eff" = off ]; then return 0; fi
    if [ "$eff" = alternate ]; then
        steps "$B" "$BM" 1 600 0 600 &&
        steps "$Y" "$YM" 0 600 1 600
        return $?
    fi
    case "$color" in
        blue) effect_one "$B" "$BM" "$eff" no;;
        orange) effect_one "$Y" "$YM" "$eff" no;;
        white)
            # Если хотя бы один канал бинарный, оба имитируют дыхание волной.
            if [ "$eff" = breath ] && { [ "$BM" -eq 1 ] || [ "$YM" -eq 1 ]; }; then
                sync=binary
            fi
            effect_one "$B" "$BM" "$eff" "$sync" && effect_one "$Y" "$YM" "$eff" "$sync";;
        *) return 1;;
    esac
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
    local h s v u f z t fail=0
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
    case "$seconds" in ''|*[!0-9]*) return 1;; esac
    [ "$seconds" -ge 1 ] && [ "$seconds" -le 86400 ] || return 1
    now=$(date +%s) || return 1
    # mktemp + rename; содержимое не исполняется.
    local tmp
    tmp=$(mktemp /tmp/spooky-led.event.XXXXXX) || return 1
    printf '%s %s\n' "$name" "$((now+seconds))" > "$tmp" && mv -f "$tmp" "$EVENT_FILE" || { rm -f "$tmp"; return 1; }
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
run() {
    local old='' misses=0 last_strategy='' event
    init_leds || { log 'LED initialization failed'; return 1; }
    trap 'reset_both >/dev/null 2>&1; exit 0' TERM INT
    # До первого корректного ответа не показываем ложную норму.
    profile unknown || return 1
    old=unknown
    while :; do
        if read_state; then
            misses=0
            if [ "$MODE" = normal ]; then
                if [ "$STRATEGY_ALERT_SECONDS" -gt 0 ] && [ -n "$last_strategy" ] &&
                   [ -n "$STRATEGY" ] && [ "$STRATEGY" != "$last_strategy" ]; then
                    set_event strategy "$STRATEGY_ALERT_SECONDS" || :
                fi
                [ -z "$STRATEGY" ] || last_strategy=$STRATEGY
                if event=$(active_event); then MODE=$event
                elif night_now; then MODE=night; fi
            fi
        else
            misses=$((misses+1))
            if [ "$misses" -lt "$UNKNOWN_AFTER" ]; then sleep "$POLL_SECONDS"; continue; fi
            MODE=unknown
        fi
        if [ "$MODE" != "$old" ]; then
            if profile "$MODE"; then
                log "mode=$MODE"; old=$MODE
            else
                # Неподдерживаемый триггер: гасим LED, не показываем ложную норму.
                reset_both || :
                log "effect failed for mode=$MODE; LEDs off"
                old=$MODE
            fi
        fi
        sleep "$POLL_SECONDS"
    done
}
case "${1:-run}" in
    run) run;;
    show) init_leds && { if [ "$#" -eq 2 ]; then profile "$2"; elif [ "$#" -eq 3 ]; then apply "$2" "$3"; else exit 2; fi; };;
    leds) list_leds;;
    detect) detect_leds;;
    doctor) doctor;;
    state) if read_state; then printf '%s\n' "$MODE"; else printf 'unknown\n'; exit 1; fi;;
    event) set_event "${2:-}" "${3:-30}";;
    clear-event) rm -f "$EVENT_FILE";;
    *) echo 'Usage: spooky-led {run|state|leds|detect|doctor|show PROFILE|show COLOR EFFECT|event NAME [SECONDS]|clear-event}' >&2; exit 2;;
esac
