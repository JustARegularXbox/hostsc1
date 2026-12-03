#!/usr/bin/env bash

if [[ "$#" -ne "3" ]]; then
	echo "Incorrect usage." >&2
	exit
fi

HOST="$1"; shift
IP="$1"; shift
DNS="$1"; shift

FOUND_FLAG=0
NAME_FLAG=0

while read -r TYPE NS_ADDRESS; do
	if [[ "$TYPE" = "Name:" ]]; then
		NAME_FLAG=1
	fi

	if [[ "$TYPE" = "Address:" ]] && [[ "$NAME_FLAG" = "1" ]]; then
		if [[ "$IP" = "$NS_ADDRESS" ]]; then
			FOUND_FLAG=1
			break
		fi
		NAME_FLAG=0
	fi
done < <(nslookup "$HOST" "$DNS")

if [[ "$FOUND_FLAG" = "1" ]]; then
	echo "Hostname $HOST is correct for IP $IP and DNS $DNS."
else
	echo "Pair incorrect." >&2
fi
