#!/bin/bash
rsync -av --rsync-path="sudo rsync" /var/www/virtual/$1/htdocs/ $ISP_SSH_USER@$2.$ISP_DOMINIO:/var/www/$1/web/
