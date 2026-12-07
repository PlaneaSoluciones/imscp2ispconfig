#!/bin/bash
# excluimos carpetas especiales que no son clientes
clientes=`find /var/www/virtual/ -maxdepth 1 -mindepth 1 -type d -iname '*.*' -printf '%h/%f\n' | sed -e 's/\/var\/www\/virtual\///'`

for client in $clientes
do

#       echo $client
#       echo "cp -pr /var/www/virtual/$client/backups/* /mnt/backups/panel2/$client/" >> $HOME/log
        mkdir /mnt/backups/panel2/$client
        cp /var/www/virtual/$client/backups/* /mnt/backups/panel2/$client/

done

# vemos como avanza el script
# watch -n 10 'ls -lhA /mnt/backups/panel2/ | tail -n 5' 
