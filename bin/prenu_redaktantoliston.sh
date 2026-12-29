#!/bin/bash

# Ni akiras la liston de redaktantoj kiel simpla teksto
set -e

basedir=${HOME}
etc=${basedir}/etc
redj=${etc}/voko.redaktantoj
timeout=60
retry=3

REVO_HOST="reta-vortaro.de"
url=https://${REVO_HOST}${ADM_URL}/redaktantoj.pl

# Ne anstataŭigu la antaŭan liston antaŭ ol la nova estas kompleta.
tmp=$(mktemp "${redj}.XXXXXX")
trap 'rm -f "$tmp"' EXIT
echo "${redj} <- ${url}"
curl -o "$tmp" --fail --user "${ADM_USER}:${ADM_PASSWORD}" --max-time "$timeout" --retry "$retry" "$url"

# processmail.pl serĉas adresojn inter < kaj >. Ankaŭ erarpaĝo povas
# alveni kun HTTP-stato 200.
if ! grep -Eq '^[^#<]*<[^<>[:space:]@]+@[^<>[:space:]@]+>' "$tmp"; then
  echo "Neniu redaktanto trovita en la elŝutita listo!" >&2
  exit 1
fi

mv "$tmp" "$redj"
wc "$redj"
