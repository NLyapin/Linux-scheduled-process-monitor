# Система мониторинга процесса test

Этот проект содержит bash скрипт и systemd сервисы для мониторинга процесса `test` в Linux системе.

## Описание

Система мониторинга выполняет следующие функции:

1. **Автозапуск при загрузке системы** - использует systemd для автоматического запуска
2. **Периодический мониторинг** - проверяет процесс каждую минуту
3. **HTTP уведомления** - отправляет данные на сервер мониторинга по HTTPS
4. **Логирование событий** - записывает информацию о перезапусках процесса и ошибках
5. **Обработка ошибок** - корректно обрабатывает недоступность сервера мониторинга

## Требования

- Linux система с systemd
- Bash shell
- curl (для HTTP запросов)
- Права root для установки

## Установка

### Автоматическая установка

```bash
sudo ./install.sh
```

### Ручная установка

1. **Установка скрипта мониторинга:**
```bash
sudo cp monitor_test.sh /usr/local/bin/monitor_test.sh
sudo chmod +x /usr/local/bin/monitor_test.sh
```

2. **Установка systemd сервисов:**
```bash
sudo cp monitor-test.service /etc/systemd/system/
sudo cp monitor-test.timer /etc/systemd/system/
sudo systemctl daemon-reload
```

3. **Включение и запуск:**
```bash
sudo systemctl enable monitor-test.timer
sudo systemctl start monitor-test.timer
```

## Конфигурация

Основные параметры можно изменить в файле `/usr/local/bin/monitor_test.sh`:

```bash
PROCESS_NAME="test"                                    # Имя процесса для мониторинга
MONITORING_URL="https://test.com/monitoring/test/api" # URL сервера мониторинга
LOG_FILE="/var/log/monitoring.log"                    # Путь к лог файлу
PID_FILE="/var/run/monitor_test.pid"                  # Путь к PID файлу
```

## Использование

### Управление сервисом

```bash
# Проверка статуса таймера
sudo systemctl status monitor-test.timer

# Проверка статуса сервиса
sudo systemctl status monitor-test.service

# Просмотр логов сервиса
sudo journalctl -u monitor-test.service

# Просмотр логов мониторинга
sudo tail -f /var/log/monitoring.log

# Остановка мониторинга
sudo systemctl stop monitor-test.timer

# Запуск мониторинга
sudo systemctl start monitor-test.timer

# Перезапуск мониторинга
sudo systemctl restart monitor-test.timer
```

### Ручной запуск скрипта

```bash
# Запуск скрипта вручную
sudo /usr/local/bin/monitor_test.sh
```

## Логирование

Система ведет подробные логи в файле `/var/log/monitoring.log`:

- **INFO** - информация о перезапусках процесса
- **SUCCESS** - успешная отправка данных на сервер
- **ERROR** - ошибки подключения к серверу или отправки данных

Пример логов:
```
[2024-01-15 10:30:15] INFO: Process test monitoring started. Current PID: 1234
[2024-01-15 10:31:15] SUCCESS: Monitoring data sent successfully for process test (PID: 1234)
[2024-01-15 10:32:15] INFO: Process test was restarted. Previous PID: 1234, Current PID: 5678
[2024-01-15 10:33:15] ERROR: Monitoring server https://test.com/monitoring/test/api is not accessible
```

## Формат данных

Скрипт отправляет на сервер мониторинга JSON данные в следующем формате:

```json
{
    "process_name": "test",
    "pid": 1234,
    "status": "running",
    "timestamp": "2024-01-15T10:30:15+00:00",
    "hostname": "server.example.com"
}
```

## Удаление

### Автоматическое удаление

```bash
sudo ./uninstall.sh
```

### Ручное удаление

```bash
# Остановка и отключение сервисов
sudo systemctl stop monitor-test.timer
sudo systemctl disable monitor-test.timer

# Удаление файлов
sudo rm -f /etc/systemd/system/monitor-test.service
sudo rm -f /etc/systemd/system/monitor-test.timer
sudo rm -f /usr/local/bin/monitor_test.sh
sudo rm -f /var/run/monitor_test.pid

# Перезагрузка systemd
sudo systemctl daemon-reload
```

## Безопасность

Сервис настроен с учетом принципов безопасности:

- Запуск от имени root с ограниченными правами
- Изоляция файловой системы (`ProtectSystem=strict`)
- Ограничение доступа к домашним директориям (`ProtectHome=true`)
- Ограничения на использование памяти и CPU
- Запрет на получение новых привилегий (`NoNewPrivileges=true`)

## Устранение неполадок

### Проверка зависимостей

```bash
# Проверка наличия curl
which curl

# Проверка версии systemd
systemctl --version
```

### Проверка логов

```bash
# Логи systemd
sudo journalctl -u monitor-test.service -f

# Логи мониторинга
sudo tail -f /var/log/monitoring.log

# Все логи с ошибками
sudo journalctl -u monitor-test.service --priority=err
```

### Тестирование подключения

```bash
# Тест подключения к серверу мониторинга
curl -v https://test.com/monitoring/test/api

# Тест с таймаутом
curl --max-time 10 --connect-timeout 10 https://test.com/monitoring/test/api
```

### Проверка процесса

```bash
# Поиск процесса test
pgrep -f test

# Подробная информация о процессе
ps aux | grep test
```