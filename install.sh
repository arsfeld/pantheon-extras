#!/bin/sh
# Adds the pantheon-extras apt repository and installs what you name:
#
#   wget -qO- https://arsfeld.github.io/pantheon-extras/install.sh | sh -s dock search
#
# Without names it asks. Running it again is safe.
set -eu

url=https://arsfeld.github.io/pantheon-extras
key=/usr/share/keyrings/pantheon-extras.gpg
list=/etc/apt/sources.list.d/pantheon-extras.list

extras='dock            the dock, plus icon zoom, an apps grid and folder stacks
tiling          windows in a strip that scrolls, like PaperWM
control-center  Wi-Fi, Bluetooth, sound and more in one popover
power           the battery icon, plus watts, temperatures and health
search          apps, files and sums in one window, plus clipboard history
stats           live processor, memory and network in the top bar
terminal        elementary Terminal on the Ghostty engine'

fail() { echo "$*" >&2; exit 1; }

# In a subshell, because dash exits when a redirection on `:` fails.
has_terminal() { (: < /dev/tty) 2> /dev/null; }

package() {
  case $1 in
    dock | control-center | power | search | stats) echo "pantheon-$1" ;;
    tiling) echo pantheon-paper ;;
    terminal) echo pantheon-terminal-ghostty ;;
    pantheon-* | libghostty-gtk-*) echo "$1" ;;
    *) return 1 ;;
  esac
}

# The script itself arrives on standard input, so questions go to the terminal.
ask() {
  has_terminal || fail "Say what to install, such as: sh -s dock search"
  echo "What would you like to install?" >&2
  echo >&2
  echo "$extras" | awk '{ printf "  %d  %s\n", NR, $0 }' >&2
  echo >&2
  printf 'Numbers, such as 1 3, or all: ' >&2
  read -r answer < /dev/tty
  for word in $answer; do
    case $word in
      all) echo "$extras" | awk '{ print $1 }' ;;
      [1-7]) echo "$extras" | awk -v n="$word" 'NR == n { print $1 }' ;;
      *) echo "$word" ;;
    esac
  done
}

# In a function, so that a download cut short runs nothing.
main() {
  codename=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-}")
  [ "$codename" = noble ] || fail "These packages are for elementary OS 8 only."
  [ "$(dpkg --print-architecture)" = amd64 ] || fail "These packages are for 64-bit Intel and AMD computers only."

  [ $# -gt 0 ] || set -- $(ask)
  [ $# -gt 0 ] || fail "Nothing chosen."
  packages=
  for name; do
    packages="$packages $(package "$name")" || fail "There is no extra called $name."
  done

  sudo=sudo
  [ "$(id -u)" != 0 ] || sudo=

  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  if command -v wget > /dev/null; then
    wget -qO "$tmp" "$url/pantheon-extras.gpg"
  else
    curl -fsSLo "$tmp" "$url/pantheon-extras.gpg"
  fi || fail "Could not download the signing key."

  echo "Adding $url to apt"
  $sudo install -m 644 "$tmp" "$key"
  # signed-by: this key is trusted for this repository only.
  echo "deb [signed-by=$key] $url noble main" | $sudo tee "$list" > /dev/null
  $sudo apt-get update -q

  # With a terminal, apt shows what it will do and asks first.
  if has_terminal; then
    $sudo apt-get install $packages < /dev/tty
  else
    $sudo apt-get install -y $packages
  fi

  echo
  echo "Done. Log out and back in to see what is new."
}

main "$@"
