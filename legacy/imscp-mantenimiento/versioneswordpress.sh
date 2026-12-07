#/bin/bash


versions=$(grep -rnw /var/www/virtual/*/htdocs/readme.html -e 'Version' | cut -d'?' -f5,20-)

#echo $versions

num=1;
for i in $versions
do
#site=$(sed -e 's/.*Version \([0-9]\+\).*/\1/g' $i)

#	echo $num

	if [ "$num" -eq "1" ]
	then
		site=$(echo $i | cut -d'/' -f5,20-)
		printf "$site: "
	fi

        if [ "$num" -eq "5" ]
        then
                printf "$i\n"
        fi

	num=$((num + 1))
	if [ "$num" -eq "6" ]
	then
		num=1
	fi

done
