# Описане
Параметры определенны в config.yaml  
При старте создается интерфейс с адресом 198.168.99.1/30  
Удаляется default route wlo1 адаптера  
Прописывается новый default route через тунель  
Для адресов wlo1 сети и адреса из списка DIRECT_IP_ADRESSES добавляются маршруты не через тунель  
После остановки удаляется маршрут default через тонель и добавляется через wlo1  

1) Запуск сервиса **tun2socks.service**  
2) добавить маршруты **up.sh**  
3) удалить добавленные маршруты **down.sh**  

## tun2socks binary
```
wget -q -o /tmp/tun2socks.zip https://github.com/xjasonlyu/tun2socks/releases/download/v2.6.0/tun2socks-freebsd-amd64.zip
mkdir -p /usr/local/etc/tun2socks/
unzip -p /tmp/tun2socks.zip tun2socks-freebsd-amd64 > /usr/local/etc/tun2socks/tun2socks
chmod +x /usr/local/etc/tun2socks/tun2socks
```

## Install
```
sudo useradd --system --no-create-home --shell /usr/sbin/nologin tun2socks
sudo cp tun2socks.service /etc/systemd/system/tun2socks.service
cp up.sh /opt/tun2socks/up.sh
cp down.sh /opt/tun2socks/down.sh
cp .env /opt/tun2socks/.env

cp config.yaml /opt/tun2socks/config.yaml

systemctl daemon-reload 
systemctl status tun2socks.service
systemctl stop tun2socks.service
systemctl start tun2socks.service
```

Все завезено в systemd, добавление/очистака маршрутов, только запустить сервис