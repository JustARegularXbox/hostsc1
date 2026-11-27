#!/usr/bin/bash

cat /etc/hosts |
while read IP NAME REST; do
	if [ "${IP:0:1}" = "#" ] || [ -z "$IP" ]; then
		continue
	fi

	FOUND_FLAG=0
	NAME_FLAG=0
	
	nslookup "$NAME" |
	while read TYPE NS_ADDRESS && [ "$FOUND_FLAG" = "0" ]; do
		if [ "$TYPE" = "Name:" ]; then
			NAME_FLAG=1
		fi

		if [ "$TYPE" = "Address:" ] && [ "$NAME_FLAG" = "1" ]; then
			if [ "$IP" = "$NS_ADDRESS" ]; then
				FOUND_FLAG=1
			fi
			NAME_FLAG=0
		fi

		echo "$FOUND_FLAG" > /tmp/found_flag
	done

	FOUND_FLAG=$(cat /tmp/found_flag)
	if [ "$FOUND_FLAG" = "0" ]; then
		echo "Bogus IP for $NAME in /etc/hosts!"
	fi
done
