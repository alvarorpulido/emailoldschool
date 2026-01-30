#!/bin/bash

export DEBIAN_FRONTEND=noninteractive
sudo apt update && sudo apt upgrade -y

echo "example.test" > /etc/mailname
echo "postfix postfix/mailname string example.test" | debconf-set-selections
echo "postfix postfix/main_mailer_type select Internet Site" | debconf-set-selections

sudo apt-get install postfix -y && sudo apt-get install dovecot-core -y && sudo apt-get install dovecot-imapd -y && sudo apt-get install dovecot-pop3d -y && sudo apt-get install mailutils -y
sudo apt-get install apache2 -y 
# Hostname y dominio
postconf -e "myhostname = srv.example.test"
postconf -e "mydomain = example.test"
postconf -e "myorigin = /etc/mailname"
postconf -e "inet_interfaces = all"
postconf -e "home_mailbox = Maildir/"
postconf -e "mynetworks = 127.0.0.0/8 192.168.57.0/24 10.112.0.0/16"

# Usuarios
useradd -m alice
echo "alice:alice123" | chpasswd

useradd -m bob
echo "bob:bob123" | chpasswd

# Crear Maildir
for u in alice bob; do
  sudo -u $u maildirmake.dovecot /home/$u/Maildir
done

# ---------- DOVECOT ----------
sed -i 's|^#mail_location =.*|mail_location = maildir:~/Maildir|' /etc/dovecot/conf.d/10-mail.conf
sed -i 's/^#disable_plaintext_auth = yes/disable_plaintext_auth = no/' /etc/dovecot/conf.d/10-auth.conf
sed -i 's/^ssl = yes/ssl = no/' /etc/dovecot/conf.d/10-ssl.conf


mkdir -p /var/www/html/.well-known/autoconfig/mail

cat > /var/www/html/.well-known/autoconfig/mail/config-v1.1.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<clientConfig version="1.1">
  <emailProvider id="example.test">
    <domain>example.test</domain>

    <incomingServer type="imap">
      <hostname>imap.example.test</hostname>
      <port>143</port>
      <socketType>plain</socketType>
      <username>%EMAILLOCALPART%</username>
      <authentication>password-cleartext</authentication>
    </incomingServer>

    <outgoingServer type="smtp">
      <hostname>smtp.example.test</hostname>
      <port>25</port>
      <socketType>plain</socketType>
      <username>%EMAILLOCALPART%</username>
      <authentication>password-cleartext</authentication>
    </outgoingServer>

  </emailProvider>
</clientConfig>
EOF

systemctl restart apache2
systemctl restart postfix
systemctl restart dovecot
systemctl enable postfix
systemctl enable dovecot