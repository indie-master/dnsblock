# DNSBlock — Легковесный блокировщик рекламы на базе dnsmasq

DNSBlock — это скрипт для установки и управления dnsmasq с блокировкой рекламы и трекеров, преимущественно для российских сайтов. Скрипт поддерживает автообновление блок-листов, CLI для управления сервисом и возможность добавления новых списков.

Особенности

Легковесный и не требует много ресурсов.

Автоматическое обновление блок-листов.

Удобное CLI: старт, стоп, перезагрузка, статус, просмотр логов.

Возможность добавления новых списков по ссылке.

Поддержка обновления самого скрипта через GitHub.

Все списки хранятся в /etc/hosts.d/ и подключаются к dnsmasq.

Требования

Ubuntu / Debian сервер.

root-доступ.

Установленный wget и systemctl.

Установка
### Шаг 1 — Скачиваем скрипт
```
sudo wget -O /usr/local/bin/dnsblock.sh https://raw.githubusercontent.com/indie-master/dnsblock/main/dnsblock.sh
sudo chmod +x /usr/local/bin/dnsblock.sh
```



### Шаг 2 — Установка dnsmasq и блокировщиков
```
sudo /usr/local/bin/dnsblock.sh install
```

Устанавливает dnsmasq.

Создает директории для списков блокировки: /etc/hosts.d/.

Загружает дефолтные блок-листы.

Перезапускает dnsmasq для применения правил.

### Шаг 3 — Проверка работы

Проверим блокировку рекламы на тестовых доменах:
```
dig doubleclick.net @127.0.0.1
dig ads.rambler.ru @127.0.0.1
```

Если в секции ANSWER вы видите 0.0.0.0 или статус NXDOMAIN, блокировка работает.

### Шаг 4 — Добавление новых списков
```
sudo /usr/local/bin/dnsblock.sh add <URL_списка>
```

Например:
```
sudo /usr/local/bin/dnsblock.sh add https://example.com/mylist.txt
```

После добавления нового списка необходимо выполнить update, чтобы применить изменения.

### Шаг 5 — Обновление блок-листов

```
sudo /usr/local/bin/dnsblock.sh update
```

Автоматически скачивает все списки из /etc/hosts.d/lists.txt и обновляет /etc/hosts.d/dnsmasq.hosts.

### Шаг 6 — Управление сервисом
```
sudo /usr/local/bin/dnsblock.sh status   # Проверить статус dnsmasq
```

```
sudo /usr/local/bin/dnsblock.sh start    # Запустить сервис
```

```
sudo /usr/local/bin/dnsblock.sh stop     # Остановить сервис
```

```
sudo /usr/local/bin/dnsblock.sh restart  # Перезапустить сервис
```

```
sudo /usr/local/bin/dnsblock.sh logs     # Просмотр логов сервиса
```

### Шаг 7 — Автообновление скрипта
sudo /usr/local/bin/dnsblock.sh update-script


Скачивает последнюю версию скрипта с GitHub.

Сохраняет и делает его исполняемым.

### Шаг 8 — Автоматическое ежедневное обновление списков (Crontab)

Добавьте задание в crontab для автоматического обновления:
```
sudo crontab -e
```

Добавьте строку:
```
0 3 * * * /usr/local/bin/dnsblock.sh update >/dev/null 2>&1
```

Это будет обновлять блок-листы каждый день в 3:00 ночи.

Файловая структура
/usr/local/bin/dnsblock.sh  # основной скрипт
/etc/hosts.d/                # директория для блок-листов
/etc/hosts.d/dnsmasq.hosts  # объединенный файл для dnsmasq
/etc/hosts.d/lists.txt       # список всех источников блок-листов

Дефолтные источники

AdGuard SDNS Filter

AdGuard Cyrillic Filters — adservers

AdGuard RussianFilter — adservers_firstparty

AdGuard Cyrillic Filters — adservers_firstparty

AdGuard Cyrillic Filters — adservers

Примечания

Скрипт полностью совместим с Ubuntu/Debian.

Может работать на VPS с ограниченными ресурсами.

Использует легковесный dnsmasq и локальный hosts файл для блокировки рекламы.

Можно добавлять новые списки для любых доменов через CLI.
