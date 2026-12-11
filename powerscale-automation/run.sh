#!/usr/bin/env bash
# Bootstrap (first run) and launch the PowerScale activity menu.
#   ./run.sh                          interactive menu
#   ./run.sh nfs_create               skip the menu
#   ./run.sh nfs_create -e @examples/nfs_create.yml   non-interactive
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -d .venv ]; then
  echo ">> First run: creating .venv and installing Ansible + OneFS SDK"
  python3 -m venv .venv
  .venv/bin/pip install -q -r requirements.txt
  .venv/bin/ansible-galaxy collection install -r requirements.yml -p .collections
fi
export ANSIBLE_COLLECTIONS_PATH="$PWD/.collections"
# shellcheck disable=SC1091
. .venv/bin/activate

args=()
if [ $# -gt 0 ] && [[ "$1" != -* ]]; then args+=(-e "activity=$1"); shift; fi
exec ansible-playbook site.yml "${args[@]}" "$@"
