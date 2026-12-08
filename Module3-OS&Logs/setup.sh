#!/bin/bash


set -e # exit on unexpected error   

#1 create users
# check if users exist

for user in alice bob svc_www; do
    if id "$user" &>/dev/null; then
        echo "$user already exists"
    else
        echo "Creating $user"
        sudo adduser --disabled-password --gecos "" "$user"
    fi
done

#2
#make folders 
sudo mkdir -p /srv/web/public /srv/web/confidential /srv/web/uploads


#set permissions
sudo chmod 755 /srv/web/public

sudo chown alice:bob /srv/web/confidential
sudo chmod 750 /srv/web/confidential

sudo chown svc_www /srv/web/uploads
sudo chmod 750 /srv/web/uploads


#4 create temp file w script

sudo_perm="svc_www ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx"
tmpfile="/etc/sudoers.d/.svc_www-restart.tmp"

echo "$sudo_perm" | sudo tee "$tmpfile" >/dev/null
sudo chown root:root "$tmpfile"
sudo chmod 0440 "$tmpfile"

if sudo visudo -cf "$tmpfile" >/dev/null 2>&1; then
    sudo mv "$tmpfile" /etc/sudoers.d/svc_www-restart
    echo "Setup completed successfully"
    exit 0
else
    sudo rm -f "$tmpfile"
    echo "Sudoers validation failed — not installing" >&2
    exit 1
fi
