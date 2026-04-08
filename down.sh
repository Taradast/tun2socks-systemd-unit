#!/bin/bash
set -e
source /opt/tun2socks/.env

del_tun_routes() {
    # удалить маршруты которые добавил up.sh
    # только DIRECT_IP_ADRESSES, маршруты tun интерфейса удалятся сами после стопа сервиса
    for ip in $DIRECT_IP_ADRESSES; do
        echo "Удаляем маршрут для адреса $ip"
        ip route del $ip
    done
}

del_tun_routes
