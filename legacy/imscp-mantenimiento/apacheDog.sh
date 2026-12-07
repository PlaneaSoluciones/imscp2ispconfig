#!/bin/bash
# Script that checks whether apache is still up, and if not:
# - e-mail the last bit of log files
# - kick some life back into it
# -- Thomas, 20050606

PATH=/bin:/usr/bin
THEDIR=/tmp/apache-watchdog
EMAIL="${AVISOS_EMAIL:?falta AVISOS_EMAIL}"
TIMESTAMP=`date +%Y-%m-%d_%H-%M-%S`
mkdir -p $THEDIR

if ( wget --timeout=30 -q -P $THEDIR "https://${PANEL_HOST:?falta PANEL_HOST}/robots.txt" )
then
    # we are up
    touch ~/.apache-was-up
else
    # down! but if it was down already, don't keep spamming
    if [[ -f ~/.apache-was-up ]]
    then
        # write a nice e-mail
        echo -n "apache crashed at " > $THEDIR/mail_$TIMESTAMP
        date >> $THEDIR/mail_$TIMESTAMP
        echo >> $THEDIR/mail_$TIMESTAMP
        echo "Access log:" >> $THEDIR/mail_$TIMESTAMP
        tail -n 30 /var/log/syslog >> $THEDIR/mail_$TIMESTAMP
        echo >> $THEDIR/mail_$TIMESTAMP
        echo "Error log:" >> $THEDIR/mail_$TIMESTAMP
        tail -n 30 /var/log/apache2/error.log >> $THEDIR/mail_$TIMESTAMP
        echo >> $THEDIR/mail_$TIMESTAMP
        # kick apache
        echo "Now kicking apache..." >> $THEDIR/mail_$TIMESTAMP
        /etc/init.d/apache2 stop >> $THEDIR/mail_$TIMESTAMP 2>&1
        killall -9 apache2 >> $THEDIR/mail_$TIMESTAMP 2>&1
        /etc/init.d/apache2 start >> $THEDIR/mail_$TIMESTAMP 2>&1
        # send the mail
        echo >> $THEDIR/mail_$TIMESTAMP
        echo "Good luck troubleshooting!" >> $THEDIR/mail_$TIMESTAMP
        mail -s "apache-watchdog: apache crashed" $EMAIL < $THEDIR/mail_$TIMESTAMP
        rm ~/.apache-was-up
    fi
fi

rm -rf $THEDIR/robots*
