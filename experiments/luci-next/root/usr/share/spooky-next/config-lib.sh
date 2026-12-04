#!/bin/sh
# Fixed schema. Never execute configuration text supplied by an RPC client.
KEYS='BLUE_LED ORANGE_LED RED_LED ENGINE NORMAL_COLOR NORMAL_EFFECT TESTING_COLOR TESTING_EFFECT ERROR_COLOR ERROR_EFFECT UNKNOWN_COLOR UNKNOWN_EFFECT UNKNOWN_AFTER POLL_SECONDS UBUS_TIMEOUT PRIORITY REQUIRE_VPN MONITOR_MODE FAST_ON_MS FAST_OFF_MS SLOW_ON_MS SLOW_OFF_MS TIMER_ON_MS TIMER_OFF_MS BREATH_MS NETDEV WIFI_PHY WAVE_STEPS CUSTOM_STEPS NIGHT_START NIGHT_END STRATEGY_COLOR STRATEGY_EFFECT SSH_COLOR SSH_EFFECT INTERNET_COLOR INTERNET_EFFECT CPU_COLOR CPU_EFFECT THERMAL_COLOR THERMAL_EFFECT SECURITY_COLOR SECURITY_EFFECT DEVICE_COLOR DEVICE_EFFECT UPDATE_COLOR UPDATE_EFFECT STRATEGY_ALERT_SECONDS DETECT_CPU CPU_THRESHOLD DETECT_THERMAL THERMAL_THRESHOLD DETECT_DEVICE DEVICE_ALERT_SECONDS DETECT_INTERNET INTERNET_TARGET INTERNET_INTERVAL INTERNET_FAILURES'
valid_key() {
    case "$1" in ''|*[!A-Z_]*) return 1;; esac
    case " $KEYS " in *" $1 "*) return 0;; *) return 1;; esac
}
valid_number() {
    case "$1" in ''|*[!0-9]*) return 1;; esac
    [ "${#1}" -le 6 ] || return 1
    case "$1" in 0|[1-9]*) :;; *) return 1;; esac
    [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}
valid_name() {
    case "$1" in ''|[!A-Za-z0-9_]*|*[!A-Za-z0-9_.:@-]*) return 1;; esac
    [ "${#1}" -le 64 ]
}
valid_pattern() {
    case "$1" in ''|*[!0-9\ ]*) return 1;; esac
    [ "${#1}" -le 1024 ] || return 1
    set -- $1
    [ "$#" -ge 4 ] && [ "$#" -le 128 ] && [ $(( $# % 2 )) -eq 0 ] || return 1
    while [ "$#" -gt 0 ]; do
        case "$1" in 0|1) :;; *) return 1;; esac
        valid_number "$2" 1 60000 || return 1
        shift 2
    done
}
valid_value() {
    valid_key "$1" || return 1
    case "$1" in
        *_COLOR) case "$2" in blue|orange|white|off|red|pink|fire|rose) return 0;; esac;;
        *_EFFECT) case "$2" in steady|heartbeat|breath|wave|slow|fast|double|triple|pulse|alternate|custom|morse|timer|netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity|off) return 0;; esac;;
        RED_LED) [ -z "$2" ] || valid_name "$2"; return $?;;
        ENGINE) case "$2" in kernel|auto|sync) return 0;; esac;;
        BLUE_LED|ORANGE_LED|NETDEV|WIFI_PHY) valid_name "$2"; return $?;;
        MONITOR_MODE) case "$2" in zms|standalone) return 0;; esac;;
        PRIORITY) case "$2" in error|testing) return 0;; esac;;
        REQUIRE_VPN|DETECT_CPU|DETECT_THERMAL|DETECT_DEVICE|DETECT_INTERNET) case "$2" in 0|1) return 0;; esac;;
        CPU_THRESHOLD) valid_number "$2" 10 100; return $?;;
        THERMAL_THRESHOLD) valid_number "$2" 30 120; return $?;;
        DEVICE_ALERT_SECONDS) valid_number "$2" 1 3600; return $?;;
        INTERNET_INTERVAL) valid_number "$2" 10 3600; return $?;;
        INTERNET_FAILURES) valid_number "$2" 1 10; return $?;;
        INTERNET_TARGET) case "$2" in ''|*[!0-9.]*) return 1;; esac
            [ "${#2}" -le 15 ] || return 1
            printf "%s\n" "$2" | awk -F. 'NF==4 { for(i=1;i<=4;i++) if($i !~ /^[0-9]+$/ || length($i)>3 || $i>255 || (length($i)>1 && substr($i,1,1)=="0")) exit 1; ok=1 } END { if(!ok) exit 1 }'; return $?;;
        UNKNOWN_AFTER) valid_number "$2" 1 100; return $?;;
        POLL_SECONDS) valid_number "$2" 1 3600; return $?;;
        UBUS_TIMEOUT) valid_number "$2" 1 300; return $?;;
        BREATH_MS) valid_number "$2" 50 60000; return $?;;
        *_MS) valid_number "$2" 1 60000; return $?;;
        STRATEGY_ALERT_SECONDS) valid_number "$2" 0 86400; return $?;;
        *_STEPS) valid_pattern "$2"; return $?;;
        NIGHT_START|NIGHT_END)
            case "$2" in '') return 0;; [01][0-9]:[0-5][0-9]|2[0-3]:[0-5][0-9]) return 0;; esac;;
    esac
    return 1
}
# Only literal, complete, unique fields. Values are validated before export.
load_next() {
    local line key value seen=' '
    [ -r "$1" ] && [ ! -L "$1" ] || return 1
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in ''|\#*) continue;; *=*) :;; *) return 1;; esac
        key=${line%%=*}; value=${line#*=}
        valid_key "$key" || return 1
        case "$seen" in *" $key "*) return 1;; esac
        case "$value" in \'*\') value=${value#?}; value=${value%?};; esac
        valid_value "$key" "$value" || return 1
        export "$key=$value"
        seen="$seen$key "
    done < "$1"
    for key in $KEYS; do case "$seen" in *" $key "*) :;; *) return 1;; esac; done
}
validate_cross() {
    local p c e
    [ "$BLUE_LED" != "$ORANGE_LED" ] || return 1
    if [ -n "$RED_LED" ]; then
        [ "$RED_LED" != "$BLUE_LED" ] && [ "$RED_LED" != "$ORANGE_LED" ] || return 1
    fi
    [ -n "$NIGHT_START" ] && [ -n "$NIGHT_END" ] || { [ -z "$NIGHT_START" ] && [ -z "$NIGHT_END" ]; } || return 1
    for p in NORMAL TESTING ERROR UNKNOWN STRATEGY SSH INTERNET CPU THERMAL SECURITY DEVICE UPDATE; do
        eval "c=\${${p}_COLOR-}; e=\${${p}_EFFECT-}"
        case "$c" in red|pink|fire|rose) [ -n "$RED_LED" ] && [ "$e" != alternate ] || return 1;; esac
        if [ "$ENGINE" = sync ] && [ "$c" != off ]; then
            case "$e" in netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity) return 1;; esac
        fi
    done
    return 0
}
validate_hardware() {
    local root="$1" n m t
    for n in "$BLUE_LED" "$ORANGE_LED" "$RED_LED"; do
        [ -n "$n" ] || continue
        valid_name "$n" || return 1
        m=$(cat "$root/$n/max_brightness" 2>/dev/null) || return 1
        valid_number "$m" 1 999999 || return 1
        if [ -n "$RED_LED" ] || [ "$ENGINE" = sync ]; then [ "$m" = 1 ] || return 1; fi
        t=$(cat "$root/$n/trigger" 2>/dev/null) || return 1
        case " $t " in *" none "*|*" [none] "*) :;; *) return 1;; esac
    done
}
write_next() {
    local key value
    for key in $KEYS; do
        eval "value=\${$key-}"
        valid_value "$key" "$value" || return 1
        echo "$key='$value'" || return 1
    done
}
