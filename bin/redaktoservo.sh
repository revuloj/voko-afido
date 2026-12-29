#!/bin/bash

# por loka uzo, t.e. ekster docker-procezujo
# Ni nur traktas retpoŝtajn redaktojn per tiu ĉi skripto.
# Ni supozas ke en la operaciumo estas instalita
# fetchmail por ricevi retpoŝtajn redaktojn kaj
# poŝtservo al kiu ni sendas konfirmojn kaj fine
# forsendas per sendmail -q

bindir="${HOME}/voko-afido/bin"
proc="${bindir}/processmail.pl"

datetime=$(date +%Y%m%d_%H%M%S)
log=${HOME}/log/redsrv-${datetime}.log

# Ne prenu retpoŝtojn, se la listo de redaktantoj ne estas aktuala.
ADM_URL=/cgi-bin/admin "${bindir}/prenu_redaktantoliston.sh" 2>&1 | tee "$log"
[[ ${PIPESTATUS[0]} == 0 ]] || exit 1

### prenu retpoŝtojn...

fetchmail 2>&1 | tee -a ${log}

#### nun traktu redaktojn kaj fine forsendu raportojn

if [[ -s /var/spool/mail/revo ]]; then
    echo -e "${proc}\nTIME:" $(date)"\n" 2>&1 | tee -a ${log}
    ${proc} 2>&1 | tee -a ${log}
    sendmail -q 2>&1 | tee -a ${log}
fi


