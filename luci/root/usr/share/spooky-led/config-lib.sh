#!/bin/sh
# Fixed schema. Never execute configuration text supplied by an RPC client.
KEYS='BLUE_LED ORANGE_LED NORMAL_COLOR NORMAL_EFFECT TESTING_COLOR TESTING_EFFECT ERROR_COLOR ERROR_EFFECT UNKNOWN_COLOR UNKNOWN_EFFECT UNKNOWN_AFTER POLL_SECONDS UBUS_TIMEOUT PRIORITY REQUIRE_VPN MONITOR_MODE FAST_ON_MS FAST_OFF_MS SLOW_ON_MS SLOW_OFF_MS TIMER_ON_MS TIMER_OFF_MS BREATH_MS NETDEV WIFI_PHY WAVE_STEPS CUSTOM_STEPS NIGHT_START NIGHT_END STRATEGY_COLOR STRATEGY_EFFECT SSH_COLOR SSH_EFFECT INTERNET_COLOR INTERNET_EFFECT CPU_COLOR CPU_EFFECT THERMAL_COLOR THERMAL_EFFECT SECURITY_COLOR SECURITY_EFFECT DEVICE_COLOR DEVICE_EFFECT UPDATE_COLOR UPDATE_EFFECT STRATEGY_ALERT_SECONDS DETECT_CPU CPU_THRESHOLD DETECT_THERMAL THERMAL_THRESHOLD DETECT_DEVICE DEVICE_ALERT_SECONDS DETECT_INTERNET INTERNET_TARGET INTERNET_INTERVAL INTERNET_FAILURES'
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
        *_COLOR) case "$2" in blue|orange|white|off) return 0;; esac;;
        *_EFFECT) case "$2" in steady|heartbeat|breath|wave|slow|fast|double|triple|pulse|alternate|custom|morse|timer|netdev|wifi-rx|wifi-tx|wifi-assoc|wifi-radio|wifi-tpt|activity|off) return 0;; esac;;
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
# Read literal KEY=value assignments only; no source/eval of file contents.
load_literals() {
    local line key value
    [ -r "$1" ] || return 1
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in ''|\#*) continue;; *=*) :;; *) continue;; esac
        key=${line%%=*}
        valid_key "$key" || continue
        value=${line#*=}
        case "$value" in \'*\'|\"*\") value=${value#?}; value=${value%?};; esac
        export "$key=$value"
    done < "$1"
    return 0
}
