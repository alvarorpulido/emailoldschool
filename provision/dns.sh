#!/bin/bash
sudo apt update && sudo apt upgrade -y
sudo apt-get install bind9 -y && sudo apt-get install bind9-utils -y

# Zona directa
cat > /etc/bind/db.example.test <<EOF
\$TTL 86400
@   IN  SOA dns.example.test. admin.example.test. (
        2026012301
        3600
        1800
        604800
        86400 )

@       IN  NS  dns.example.test.
dns     IN  A   192.168.57.10
srv     IN  A   192.168.57.20

smtp    IN  CNAME srv.example.test.
imap    IN  CNAME srv.example.test.
pop     IN  CNAME srv.example.test.

autoconfig IN A 192.168.57.20

@       IN  MX 10 srv.example.test.
EOF

# Declarar zona
cat >> /etc/bind/named.conf.local <<EOF
zone "example.test" {
    type master;
    file "/etc/bind/db.example.test";
};
EOF

systemctl restart named
systemctl enable named