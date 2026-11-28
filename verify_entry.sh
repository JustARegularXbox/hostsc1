#!/usr/bin/bash

if [[ "$#" -ne "3" ]]; then
	echo "Incorrect usage." >&2
	exit
fi

HOST="$1"; shift
IP="$1"; shift
DNS="$1"; shift

NSLOOKUP_OUTPUT=$(nslookup "$IP" "$DNS")
REGEX="name = (.*)\."

if [[ ! grep -q "error" <<< "$NSLOOKUP_OUTPUT" ]]; then
	echo "Server at IP $IP could not be reached." >&2
	exit
fi

# regex results are stored in $BASH_REMATCH
# capture groups are stored in $BASH_REMATCH[group]
# group 0 is the full match
if [[ ! "$NSLOOKUP_OUTPUT" =~ "$REGEX" ]]; then
	echo "Output doesn't match." >&2
	exit
fi

NS_HOST="${BASH_REMATCH[1]}"

if [[ "$HOST" = "$NS_HOST" ]]; then
	echo "Hostname $HOST is correct for IP $IP."
else
	echo "Pair incorrect." >&2
fi
