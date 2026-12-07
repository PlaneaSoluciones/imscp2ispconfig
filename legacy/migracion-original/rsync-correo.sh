#!/bin/bash
mailboxes=`find /var/mail/virtual/$1 -maxdepth 1 -mindepth 1 -type d -printf '%h/%f\n' | sed -e 's/\/var\/mail\/virtual\/'$1'\///'`

for mbox in $mailboxes
do
    #echo "rsync -av --rsync-path=\"sudo rsync\" /var/mail/virtual/$1/${mbox}/ $ISP_SSH_USER@$2.$ISP_DOMINIO:/var/vmail/$1/${mbox}/Maildir/" >> $HOME/log
    rsync -av --rsync-path="sudo rsync" /var/mail/virtual/$1/${mbox}/ $ISP_SSH_USER@$2.$ISP_DOMINIO:/var/vmail/$1/${mbox}/Maildir/
    
    #echo "ssh $ISP_SSH_USER@$2.$ISP_DOMINIO \"sudo chown -R vmail: /var/vmail/$1/${mbox}/\"" >> $HOME/log
    #ssh $ISP_SSH_USER@$2.$ISP_DOMINIO \"sudo chown -R vmail: /var/vmail/$1/${mbox}/\"
done

#echo "ssh $ISP_SSH_USER@$2.$ISP_DOMINIO \"sudo chown -R vmail: /var/vmail/$1/\"" >> $HOME/log
ssh $ISP_SSH_USER@$2.$ISP_DOMINIO sudo chown -R vmail: /var/vmail/$1/
