#!/usr/bin/env bash
# dnsblock.sh — установка и управление dnsmasq с блокировкой рекламы (RU)
# Версия: 1.0.0

# --- Настройки ---
HOSTS_DIR="/etc/hosts.d"
DNSMASQ_HOSTS="$HOSTS_DIR/dnsmasq.hosts"
LISTS_FILE="$HOSTS_DIR/lists.txt"
SYSTEMD_SERVICE="dnsmasq"
TMP_DIR="/tmp/dnsblock"
GITHUB_REPO="https://raw.githubusercontent.com/indie-master/dnsblock/main/dnsblock.sh"

# --- Проверка root ---
if [ "$EUID" -ne 0 ]; then
    echo "Пожалуйста, запустите скрипт от root!"
    exit 1
fi

mkdir -p "$HOSTS_DIR" "$TMP_DIR"

# --- Списки по умолчанию ---
DEFAULT_LISTS=(
"https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt"
"https://adguardteam.github.io/AdguardFilters/CyrillicFilters/common-sections/adservers.txt"
"https://adguardteam.github.io/AdguardFilters/CyrillicFilters/RussianFilter/sections/adservers_firstparty.txt"
"https://adguardteam.github.io/AdguardFilters/CyrillicFilters/common-sections/adservers_firstparty.txt"
"https://adguardteam.github.io/AdguardFilters/CyrillicFilters/common-sections/adservers.txt"
)

# --- Функции ---

install_dnsmasq() {
    echo "[*] Установка dnsmasq..."
    apt update && apt install dnsmasq -y
    systemctl enable dnsmasq
    echo "[*] dnsmasq установлен."
}

update_lists() {
    echo "[*] Обновление списков блокировки..."
    > "$DNSMASQ_HOSTS"
    # Пробуем использовать список из файла lists.txt
    if [ -f "$LISTS_FILE" ]; then
        mapfile -t LISTS < "$LISTS_FILE"
    else
        LISTS=("${DEFAULT_LISTS[@]}")
    fi

    for url in "${LISTS[@]}"; do
        echo "Загружаем: $url"
        tmp_file="$TMP_DIR/$(basename "$url")"
        if wget -q -O "$tmp_file" "$url"; then
            cat "$tmp_file" | grep -E "^(0\.0\.0\.0|127\.0\.0\.1)" >> "$DNSMASQ_HOSTS"
        else
            echo "Ошибка загрузки $url"
        fi
    done

    systemctl restart "$SYSTEMD_SERVICE"
    echo "[*] Обновление завершено."
}

add_list() {
    local url="$1"
    if [ -z "$url" ]; then
        echo "Укажите ссылку на список."
        return
    fi
    echo "$url" >> "$LISTS_FILE"
    echo "[*] Список добавлен. Запустите 'update' для применения."
}

status_dns() {
    systemctl status "$SYSTEMD_SERVICE"
}

start_dns() {
    systemctl start "$SYSTEMD_SERVICE"
}

stop_dns() {
    systemctl stop "$SYSTEMD_SERVICE"
}

restart_dns() {
    systemctl restart "$SYSTEMD_SERVICE"
}

logs_dns() {
    journalctl -u "$SYSTEMD_SERVICE" -f
}

update_script() {
    echo "[*] Обновление скрипта..."
    tmp_script="$TMP_DIR/dnsblock.sh"
    if wget -q -O "$tmp_script" "$GITHUB_REPO"; then
        chmod +x "$tmp_script"
        cp "$tmp_script" "$0"
        echo "[*] Скрипт обновлен."
    else
        echo "Ошибка загрузки обновления."
    fi
}

# --- CLI ---
case "$1" in
    install)
        install_dnsmasq
        update_lists
        ;;
    update)
        update_lists
        ;;
    add)
        add_list "$2"
        ;;
    status)
        status_dns
        ;;
    start)
        start_dns
        ;;
    stop)
        stop_dns
        ;;
    restart)
        restart_dns
        ;;
    logs)
        logs_dns
        ;;
    update-script)
        update_script
        ;;
    *)
        echo "Использование: $0 {install|update|add <url>|status|start|stop|restart|logs|update-script}"
        exit 1
        ;;
esac
