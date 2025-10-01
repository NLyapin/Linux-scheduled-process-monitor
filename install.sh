#!/bin/bash

# Установка системы мониторинга процесса test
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

check_dependencies() {
    local missing_deps=()

    if ! command -v curl &> /dev/null; then
        missing_deps+=("curl")
    fi

    if ! command -v systemctl &> /dev/null; then
        missing_deps+=("systemd")
    fi

    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_status $RED "Ошибка: Отсутствуют необходимые зависимости: ${missing_deps[*]}"
        print_status $YELLOW "Установите их с помощью пакетного менеджера вашей системы"
        exit 1
    fi
}

create_directories() {
    print_status $YELLOW "Создание необходимых директорий..."

    mkdir -p /usr/local/bin
    mkdir -p /var/log
    mkdir -p /var/run
}

install_monitoring_script() {
    print_status $YELLOW "Установка скрипта мониторинга..."

    cp monitor_test.sh /usr/local/bin/monitor_test.sh
    chmod +x /usr/local/bin/monitor_test.sh

    print_status $GREEN "Скрипт мониторинга установлен в /usr/local/bin/monitor_test.sh"
}

install_systemd_services() {
    print_status $YELLOW "Установка systemd сервисов..."

    cp monitor-test.service /etc/systemd/system/
    cp monitor-test.timer /etc/systemd/system/
    systemctl daemon-reload

    print_status $GREEN "Systemd сервисы установлены"
}

enable_services() {
    print_status $YELLOW "Включение и запуск сервисов..."

    systemctl enable monitor-test.timer
    systemctl start monitor-test.timer

    print_status $GREEN "Сервисы включены и запущены"
}

check_status() {
    print_status $YELLOW "Проверка статуса сервисов..."

    echo ""
    print_status $GREEN "Статус таймера:"
    systemctl status monitor-test.timer --no-pager

    echo ""
    print_status $GREEN "Статус сервиса:"
    systemctl status monitor-test.service --no-pager

    echo ""
    print_status $GREEN "Список активных таймеров:"
    systemctl list-timers monitor-test.timer --no-pager
}

main() {
    print_status $GREEN "=== Установка системы мониторинга процесса test ==="

    check_root
    check_dependencies
    create_directories
    install_monitoring_script
    install_systemd_services
    enable_services
    check_status

    echo ""
    print_status $GREEN "=== Установка завершена успешно! ==="
    echo ""
    print_status $YELLOW "Полезные команды:"
    echo "  systemctl status monitor-test.timer    - статус таймера"
    echo "  systemctl status monitor-test.service  - статус сервиса"
    echo "  journalctl -u monitor-test.service     - логи сервиса"
    echo "  tail -f /var/log/monitoring.log        - логи мониторинга"
    echo "  systemctl stop monitor-test.timer      - остановить мониторинг"
    echo "  systemctl start monitor-test.timer     - запустить мониторинг"
}

main "$@"
