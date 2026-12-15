#!/bin/sh
set -u

# Start fail2ban with the 3x-ipl jail
if [ "${HUZF_ENABLE_FAIL2BAN:-${XUI_ENABLE_FAIL2BAN:-}}" = "true" ]; then
    LOG_FOLDER="${HUZF_LOG_FOLDER:-${XUI_LOG_FOLDER:-/var/log/huzf}}"
    mkdir -p "$LOG_FOLDER"
    touch "$LOG_FOLDER/3xipl.log" "$LOG_FOLDER/3xipl-banned.log"

    mkdir -p /etc/fail2ban/jail.d /etc/fail2ban/filter.d /etc/fail2ban/action.d

    cat > /etc/fail2ban/jail.d/3x-ipl.conf << EOF
[3x-ipl]
enabled=true
backend=auto
filter=3x-ipl
action=3x-ipl
logpath=$LOG_FOLDER/3xipl.log
maxretry=1
findtime=32
bantime=30m
EOF

    cat > /etc/fail2ban/filter.d/3x-ipl.conf << 'EOF'
[Definition]
datepattern = ^%%Y/%%m/%%d %%H:%%M:%%S
failregex   = \[LIMIT_IP\]\s*Email\s*=\s*<F-USER>.+</F-USER>\s*\|\|\s*Disconnecting OLD IP\s*=\s*<ADDR>\s*\|\|\s*Timestamp\s*=\s*\d+
ignoreregex =
EOF

    # Ports to exempt from the ban so an over-limit proxy client can never lock
    # the administrator out of SSH or the panel. The ban still covers every other
    # TCP port (including all Xray inbounds), so IP-limit keeps working for inbounds
    # added later without regenerating these files.
    SSH_PORTS=$(grep -oE '^[[:space:]]*Port[[:space:]]+[0-9]+' /etc/ssh/sshd_config 2>/dev/null | grep -oE '[0-9]+' | paste -sd, -)
    [ -z "$SSH_PORTS" ] && SSH_PORTS="22"
    PANEL_PORT=$(/app/huzf setting -show true 2>/dev/null | grep -Eo 'port: .+' | awk '{print $2}')
    EXEMPT_PORTS="$SSH_PORTS"
    [ -n "$PANEL_PORT" ] && EXEMPT_PORTS="$EXEMPT_PORTS,$PANEL_PORT"

    IPV6_FIREWALL=0
    if command -v ip6tables >/dev/null 2>&1 && ip6tables -n -L INPUT >/dev/null 2>&1; then
        IPV6_FIREWALL=1
    fi
    IPV6_START=''
    IPV6_FLUSH=''
    IPV6_STOP=''
    IPV6_CHECK=''
    if [ "$IPV6_FIREWALL" = 1 ]; then
        IPV6_START='
              <ip6tables> -N f2b-<name>
              <ip6tables> -A f2b-<name> -j <returntype>
              <ip6tables> -I <chain> -j f2b-<name>'
        IPV6_FLUSH='
              <ip6tables> -F f2b-<name>'
        IPV6_STOP='
             <ip6tables> -D <chain> -j f2b-<name>
             <ip6tables> -F f2b-<name>
             <ip6tables> -X f2b-<name>'
        IPV6_CHECK=" && <ip6tables> -n -L <chain> | grep -q 'f2b-<name>[ \\t]'"
    else
        printf 'WARNING: IPv6 firewall unavailable; Fail2ban will enforce IPv4 bans only.\n' >&2
    fi

    cat > /etc/fail2ban/action.d/3x-ipl.conf << EOF
[INCLUDES]
before = iptables-allports.conf

[Definition]
actionstart = <iptables> -N f2b-<name>
              <iptables> -A f2b-<name> -j <returntype>
              <iptables> -I <chain> -j f2b-<name>$IPV6_START

actionflush = <iptables> -F f2b-<name>$IPV6_FLUSH

actionstop = <iptables> -D <chain> -j f2b-<name>
             <actionflush>
             <iptables> -X f2b-<name>$IPV6_STOP

actioncheck = <iptables> -n -L <chain> | grep -q 'f2b-<name>[ \\t]'$IPV6_CHECK

actionban = if echo '<ip>' | grep -q ':'; then if [ "$IPV6_FIREWALL" = 1 ]; then <ip6tables> -I f2b-<name> 1 -s <ip> -p tcp -m multiport ! --dports <exemptports> -j <ip6blocktype> && <ip6tables> -I f2b-<name> 1 -s <ip> -p udp -m multiport ! --dports <exemptports> -j <ip6blocktype>; else true; fi; else <iptables> -I f2b-<name> 1 -s <ip> -p tcp -m multiport ! --dports <exemptports> -j <blocktype> && <iptables> -I f2b-<name> 1 -s <ip> -p udp -m multiport ! --dports <exemptports> -j <blocktype>; fi
            echo "\$(date +"%%Y/%%m/%%d %%H:%%M:%%S")   BAN   [Email] = <F-USER> [IP] = <ip> banned for <bantime> seconds." >> $LOG_FOLDER/3xipl-banned.log

actionunban = if echo '<ip>' | grep -q ':'; then if [ "$IPV6_FIREWALL" = 1 ]; then <ip6tables> -D f2b-<name> -s <ip> -p tcp -m multiport ! --dports <exemptports> -j <ip6blocktype> && <ip6tables> -D f2b-<name> -s <ip> -p udp -m multiport ! --dports <exemptports> -j <ip6blocktype>; else true; fi; else <iptables> -D f2b-<name> -s <ip> -p tcp -m multiport ! --dports <exemptports> -j <blocktype> && <iptables> -D f2b-<name> -s <ip> -p udp -m multiport ! --dports <exemptports> -j <blocktype>; fi
              echo "\$(date +"%%Y/%%m/%%d %%H:%%M:%%S")   UNBAN   [Email] = <F-USER> [IP] = <ip> unbanned." >> $LOG_FOLDER/3xipl-banned.log

[Init]
name = default
chain = INPUT
iptables = iptables
ip6tables = ip6tables
blocktype = DROP
ip6blocktype = DROP
exemptports = $EXEMPT_PORTS
EOF

    if ! fail2ban-client -x start; then
        printf 'ERROR: Fail2ban failed to start with the configured 3x-ipl jail.\n' >&2
        exit 1
    fi
fi

# Certificate auto-renewal: acme.sh (installed by the panel's SSL menu) relies
# on a root crontab entry, but the crontab is lost when the container is
# recreated and crond was never started. Re-register the job and run crond so
# renewals actually fire; mount /root/.acme.sh as a volume to keep acme state.
if [ -f /root/.acme.sh/acme.sh ]; then
    /root/.acme.sh/acme.sh --install-cronjob >/dev/null 2>&1
    crond
fi

# Run Huzf
exec /app/huzf
