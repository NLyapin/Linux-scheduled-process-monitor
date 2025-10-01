#!/bin/bash

# Удаление системы мониторинга процесса test
# Требует запуск от root пользователя

set -e
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_status $RED "Ошибка: Скрипт должен быть запущен от имени root пользователя"
        exit 1
    fi
}

stop_services() {
    print_status $YELLOW "Остановка и отключение сервисов..."

    systemctl stop monitor-test.timer 2>/dev/null || true
    systemctl disable monitor-test.timer 2>/dev/null || true

    print_status $GREEN "Сервисы остановлены и отключены"
}

remove_systemd_services() {
    print_status $YELLOW "Удаление systemd сервисов..."

    rm -f /etc/systemd/system/monitor-test.service
    rm -f /etc/systemd/system/monitor-test.timer
    systemctl daemon-reload

    print_status $GREEN "Systemd сервисы удалены"
}

remove_monitoring_script() {
    print_status $YELLOW "Удаление скрипта мониторинга..."

    rm -f /usr/local/bin/monitor_test.sh

    print_status $GREEN "Скрипт мониторинга удален"
}

cleanup_files() {
    print_status $YELLOW "Очистка временных файлов..."

    rm -f /var/run/monitor_test.pid
    echo ""
    read -p "Удалить лог файл /var/log/monitoring.log? (y/N): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -f /var/log/monitoring.log
        print_status $GREEN "Лог файл удален"
    else
        print_status $YELLOW "Лог файл сохранен"
    fi
}

main() {
    print_status $GREEN "=== Удаление системы мониторинга процесса test ==="

    check_root
    stop_services
    remove_systemd_services
    remove_monitoring_script
    cleanup_files

    echo ""
    print_status $GREEN "=== Удаление завершено успешно! ==="
}

main "$@"
