#!/usr/bin/env bash
# t7 starter: the one line a new server runs. Downloads t7 into ~/t7, then hands over to its installer.
#   curl -fsSL https://raw.githubusercontent.com/t7os/install/main/start.sh | bash
# Kept in the public repo t7os/install (nothing else lives there). Its source is engine/tools/install/starter/ in t7.
# While t7os/t7 is private, this server makes its own read-only download key; only the public line is shown,
# to send to whoever gave you t7. Once t7os/t7 is public, it simply downloads.
# Safe to run again: an existing ~/t7 is updated, not replaced.
set -uo pipefail
REPO="${T7_REPO:-t7os/t7}"; T7="$HOME/t7"; KEY="$HOME/.ssh/t7_download"
export GIT_TERMINAL_PROMPT=0   # never ask for a GitHub user name: a private repository is reached with the download key
SSHC="ssh -i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o BatchMode=yes -o ConnectTimeout=15"
TTY=/dev/tty
ok()   { echo "[ok] $*"; }
work() { echo "[..] $*"; }
bad()  { echo "[fail] $*"; }
stop() { echo; echo "Stopped. To carry on, paste the same line again."; exit 130; }
trap stop INT
# this script arrives through a pipe, so every answer is read from the terminal itself
pause() { printf '%s' "$1" >"$TTY"; IFS= read -r _ <"$TTY" || stop; }

echo
echo "t7 starter: downloads t7 to this server, then sets it up."
echo "Press Ctrl+C at any time to stop; paste the same line again to carry on."
echo
[ "$(id -u)" != 0 ] || { bad "You are signed in as root. Sign in as the normal user t7 will run as, then paste the line again."; exit 1; }
[ -r "$TTY" ] || { bad "This needs a terminal (SSH or the server's console)."; exit 1; }
command -v sudo >/dev/null || { bad "sudo is missing. Ask whoever set up the server to add your user to the sudo group."; exit 1; }
if ! sudo -n true 2>/dev/null; then echo "Your server password, once (nothing shows while you type):"; sudo -v <"$TTY" || { bad "No password, so nothing was done."; exit 1; }; fi

# git and ssh, waiting for Ubuntu's own automatic updates first (a fresh server often runs them for its first minutes)
if ! command -v git >/dev/null || ! command -v ssh-keygen >/dev/null; then
  s=0
  busy() { if command -v fuser >/dev/null; then sudo -n fuser /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock /var/lib/apt/lists/lock >/dev/null 2>&1; else pgrep -x 'apt|apt-get|dpkg' >/dev/null; fi; }
  while busy; do
    printf '\r[..] Waiting for Ubuntu'"'"'s automatic updates to finish (%ds) ' "$s"; sleep 3; s=$((s+3))
    [ $s -lt 1200 ] || { echo; bad "Ubuntu's updates are still running after 20 minutes. Restart the server, then paste the line again."; exit 1; }
  done; [ $s = 0 ] || printf '\r\033[K'
  work "Installing git"
  sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 update -qq >/dev/null 2>&1
  sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 install -y -qq git openssh-client ca-certificates curl >/dev/null 2>&1 \
    || { bad "git did not install. Check the server can reach the internet, then paste the line again."; exit 1; }
fi
ok "git is installed"

public() { timeout 30 git ls-remote "https://github.com/$REPO.git" HEAD >/dev/null 2>&1 </dev/null; }
private_ok() { GIT_SSH_COMMAND="$SSHC" timeout 45 git ls-remote "git@github.com:$REPO.git" HEAD >/dev/null 2>&1 </dev/null; }

if [ -d "$T7/.git" ]; then
  work "t7 is already in $T7; fetching any updates"
  timeout 120 git -C "$T7" pull -q --ff-only </dev/null >/dev/null 2>&1 && ok "t7 is up to date" || ok "Kept the t7 already here (it could not be updated just now; that is fine)"
else
  [ ! -e "$T7" ] || [ -z "$(ls -A "$T7" 2>/dev/null)" ] || { bad "$T7 already exists and is not t7. Rename it (mv ~/t7 ~/t7-old), then paste the line again."; exit 1; }
  work "Checking GitHub"
  if public; then
    work "Downloading t7"
    timeout 600 git clone -q -o product "https://github.com/$REPO.git" "$T7" </dev/null || { bad "The download did not finish. Paste the line again."; exit 1; }
  else
    # private for now: this server's own read-only key, made here; its secret half never leaves this server
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    [ -f "$KEY" ] || ssh-keygen -q -t ed25519 -N "" -C "t7 download ($(hostname -s))" -f "$KEY"
    until private_ok; do
      echo
      echo "t7 is private for now, so this server needs permission to download it."
      echo "Send the line below to whoever gave you t7 (it is safe to send; it is not a password):"
      echo
      cat "$KEY.pub"
      echo
      pause "When they say it is added, press Enter. "
      work "Checking again"
    done
    ok "This server may download t7"
    work "Downloading t7"
    GIT_SSH_COMMAND="$SSHC" timeout 600 git clone -q -o product "git@github.com:$REPO.git" "$T7" </dev/null || { bad "The download did not finish. Paste the line again."; exit 1; }
    git -C "$T7" config core.sshCommand "${SSHC/ -o BatchMode=yes/}"
  fi
  ok "t7 downloaded into $T7"
fi
[ -x "$T7/engine/tools/install/install.sh" ] || { bad "The download looks incomplete. Move ~/t7 aside (mv ~/t7 ~/t7-old) and paste the line again."; exit 1; }
echo
exec "$T7/engine/tools/install/install.sh" run <"$TTY"
