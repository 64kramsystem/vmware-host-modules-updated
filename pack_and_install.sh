#!/bin/bash

set -o pipefail
set -o errexit
set -o nounset
set -o errtrace
shopt -s inherit_errexit

# Root runs the privileged commands directly; a regular user goes through sudo.
if [[ $EUID -eq 0 ]]; then
  c_sudo=()
else
  c_sudo=(sudo)
fi

# On failure, don't leave the (possibly root-owned) tarballs behind; on success they're already moved.
trap 'rm -f vmmon.tar vmnet.tar' EXIT

make tarballs
"${c_sudo[@]}" chown root: ./*.tar

if [[ ! -f /usr/lib/vmware/modules/source/vmmon.tar.bak ]]; then
  "${c_sudo[@]}" cp -av /usr/lib/vmware/modules/source/vmmon.tar{,.bak}
fi
if [[ ! -f /usr/lib/vmware/modules/source/vmnet.tar.bak ]]; then
  "${c_sudo[@]}" cp -av /usr/lib/vmware/modules/source/vmnet.tar{,.bak}
fi

"${c_sudo[@]}" mv -vf ./*.tar /usr/lib/vmware/modules/source/

"${c_sudo[@]}" vmware-modconfig --console --install-all
