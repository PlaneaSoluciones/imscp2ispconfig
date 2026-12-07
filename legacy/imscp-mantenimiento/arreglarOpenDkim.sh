echo -e "\n\nRemoveOldSignatures yes" >> /etc/opendkim.conf

/etc/init.d/opendkim restart
