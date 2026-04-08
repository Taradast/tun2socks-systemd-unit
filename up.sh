#!/bin/bash
set -e
source /opt/tun2socks/.env

# текущие маршруты
get_current_default_route() {
    INTERNET_GW=$(ip route show default | awk '/default/ {print $3}') # локальный шлюз
    INTERNET_GW_IF=$(ip route show default | awk '/default/ {print $5}')  # локальный интерфейс
    INTERNET_GW_METRIC=$(ip route show default | awk '/default/ {print $9}') # метрика

    # локальная сеть (WiFi) должна маршрутизироваться без тонеля
    LOCAL_NETWORK=$(ip route show | awk -v dev="$INTERNET_GW_IF" '$0 ~ dev && /proto kernel/ {print $1}' | grep $(echo $INTERNET_GW | awk -F. ' {print $1"."$2"."$3"."}'))
    echo "LOCAL_NETWORK=$LOCAL_NETWORK"
}

set_tun_routes() {
    get_current_default_route

    # маршрут по умолчанию через тонель c более приоритетной метрикой 50
    echo "ip route add default via $TUN_IF_IP dev $TUN_IF_NAME metric 50"
    ip route add default via $TUN_IF_IP dev $TUN_IF_NAME metric 50

    # адреса серверов которые должны маршрутизироваться БЕЗ тонеля
    for ip in $DIRECT_IP_ADRESSES; do
        echo "ip route add $ip via $INTERNET_GW dev $INTERNET_GW_IF"
        # 37.77.107.183 via 192.168.3.1 dev wlo1
        ip route add $ip via $INTERNET_GW dev $INTERNET_GW_IF
    done
}

# настройка tun интерфейса 
# если конфигурится строкой tun-post-up из config.yaml то не нужно
set_up_tun_if() {
    echo "Настройка интерфейса ip addr add ${TUN_IF_IP} dev ${TUN_IF_NAME}"
    ip addr add ${TUN_IF_IP} dev ${TUN_IF_NAME}
    ip link set dev ${TUN_IF_NAME} up
    set_tun_routes
}

## --- MAIN ---
# Ждем появления интерфейса до 10 секунд
for i in {1..10}; do
    if ip link show "$TUN_IF_NAME" > /dev/null 2>&1; then
        break
    fi
    echo "Ждем появления интерфейса, попытка $i из 10"
    sleep 1
done

set_up_tun_if
#set_tun_routes
#get_current_default_route
