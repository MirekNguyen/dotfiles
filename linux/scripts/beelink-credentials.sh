#!/usr/bin/env bash
set -eu
directory=/etc/samba/credentials
umask 077
if [[ -t 0 ]]; then
    read -rsp 'Beelink Samba password for binh: ' password
    echo
else
    IFS= read -r password
fi
[[ -n $password ]]
mkdir -p "$directory"
file=$(mktemp "$directory/.beelink.XXXXXX")
trap 'rm -f "$file"' EXIT
printf 'username=binh\npassword=%s\n' "$password" > "$file"
mv -f "$file" "$directory/beelink"
