#!/bin/bash
# ISP censorship bypass
# Defeats the ISP's SNI-matching DPI, which forges a TCP RST mid-handshake
# (PR_CONNECT_RESET_ERROR in Firefox, -101 in Chromium). nfqws splits the TLS
# ClientHello so the middlebox never sees a whole hostname; split-pos=2 was
# validated here with blockcheck.sh.
# Arch-only (AUR). Elsewhere use install_easy.sh from github.com/bol-van/zapret.
# Read network-dpi-block-explained.md first
set -euo pipefail

# Hostnames to desync beyond the seed list below. Kept out of the repo.
EXTRA="${DPI_EXTRA_HOSTS:-$HOME/.config/zapret-hosts.local}"

# base-devel is mandatory: makepkg needs it. nftables is NOT a zapret dependency
# (it falls back to iptables), but installing it pins which backend gets used.
sudo pacman -S --needed --noconfirm base-devel git nftables

if ! pacman -Qq zapret-git >/dev/null 2>&1; then
  build=$(mktemp -d)
  git clone --depth 1 https://aur.archlinux.org/zapret-git.git "$build/zapret-git"
  (cd "$build/zapret-git" && makepkg -si --noconfirm)
  rm -rf "$build"
fi

sudo mkdir -p /etc/zapret/hostlists

# Seed list; MODE_FILTER=autohostlist learns anything else that gets reset.
{
  cat <<'EOF'
steampowered.com
steamcommunity.com
steamstatic.com
steamcontent.com
steamserver.net
steamusercontent.com
steamgames.com
valvesoftware.com
steamcdn-a.akamaihd.net
steamuserimages-a.akamaihd.net
EOF
  [ -f "$EXTRA" ] && cat "$EXTRA"
} |
  grep -vE '^[[:space:]]*(#|$)' | sort -u |
  sudo tee /etc/zapret/hostlists/zapret-hosts-user.txt >/dev/null

# nfqws drops privileges, so it needs to own the file it writes learned hosts to.
sudo touch /etc/zapret/hostlists/zapret-hosts-auto.txt
sudo chown zapret:zapret /etc/zapret/hostlists/zapret-hosts-auto.txt

# Our own config sourcing the package's, instead of sed-patching /opt/zapret/config
# (a sed breaks silently when upstream renames a variable). HOSTLIST_BASE keeps
# the hostlists out of the package tree too, so pacman -Qkk stays clean.
sudo tee /etc/zapret/config >/dev/null <<'EOF'
# Managed by dotfiles/setup-dpi-bypass.sh. Found via ZAPRET_CONFIG, see the
# zapret.service drop-in.
. /opt/zapret/config

HOSTLIST_BASE=/etc/zapret/hostlists
NFQWS_ENABLE=1
NFQWS_PORTS_TCP=443
NFQWS_PORTS_UDP=
MODE_FILTER=autohostlist
NFQWS_OPT="
--filter-tcp=443 --dpi-desync=multisplit --dpi-desync-split-pos=2 <HOSTLIST>
"
EOF

# zapret.service ships no Environment= line, so point it at the config here.
sudo mkdir -p /etc/systemd/system/zapret.service.d
sudo tee /etc/systemd/system/zapret.service.d/10-zapret-config.conf >/dev/null <<'EOF'
[Service]
Environment=ZAPRET_CONFIG=/etc/zapret/config
EOF

sudo systemctl daemon-reload
sudo systemctl enable zapret
sudo systemctl restart zapret
