set shell := ["bash", "-uc"]

default:
  @just --list

check:
  nix flake check --all-systems --no-build

readme:
  sed -i '/<!-- homelab -->/q' README.md
  nix eval --raw .#lib.readme >> README.md

clean: gc
  nix-store --optimize

gc:
  sudo nix-collect-garbage -d

iso:
  nix build ~/nixconf#nixosConfigurations.iso.config.system.build.isoImage

ug:
  nh os switch ~/nixconf -u

up host="":
  #!/usr/bin/env bash
  set -euo pipefail
  if [ -z "{{host}}" ]; then
    nh os switch ~/nixconf
  else
    nh os switch ~/nixconf -H {{host}} --target-host {{host}} --ask --elevation-program=passwordless
    ssh {{host}} 'cd ~/nixconf && git pull'
  fi

vm host:
  #!/usr/bin/env bash
  set -euo pipefail
  nixos-rebuild build-vm --flake ~/nixconf#{{host}}
  QEMU_OPTS="-m 8192M -smp 8" ./result/bin/run-*-vm

walls := "/media/NAS/storage/Pictures/Wallpapers"

wall host file:
    #!/usr/bin/env bash
    set -euo pipefail
    file="{{file}}"
    ext="${file##*.}"
    tmp=$(mktemp -d)
    copy="$tmp/wallpaper-{{host}}.$ext"
    cp "{{walls}}/$file" "$copy"
    path=$(nix-store --add-fixed sha256 "$copy")
    hash=$(nix hash file "$copy")
    mkdir -p ~/.local/state/wallpapers
    nix-store --add-root ~/.local/state/wallpapers/{{host}} -r "$path" >/dev/null

    [ -e wallpapers.json ] || echo '{}' > wallpapers.json
    jq --arg h "{{host}}" --arg s "$hash" --arg e "$ext" \
      '.[$h] = {hash: $s, ext: $e}' wallpapers.json > "$tmp/repo.json"
    cp "$tmp/repo.json" wallpapers.json

    list="{{walls}}/nixconf.json"
    [ -e "$list" ] || echo '{}' > "$list"
    jq --arg h "{{host}}" --arg f "$file" '.[$h] = $f' "$list" > "$tmp/list.json"
    cp "$tmp/list.json" "$list"

    git add wallpapers.json
    rm -rf "$tmp"

walls-restore:
    #!/usr/bin/env bash
    set -euo pipefail
    jq -r 'to_entries[] | "\(.key)\t\(.value)"' "{{walls}}/nixconf.json" |
      while IFS=$'\t' read -r host file; do just wall "$host" "$file"; done

user := "ye"
url := "https://github.com/imadam2/nixconf.git"
pushurl := "git@github.com:imadam2/nixconf.git"

deploy host ip persist="":
  #!/usr/bin/env bash
  set -euo pipefail

  root="/tmp/{{host}}keys"
  repo="$HOME/nixconf"

  if [ "{{persist}}" = "persist" ]; then
    prefix="$root/persist"
    chowndir="/persist/home/{{user}}"
  else
    prefix="$root"
    chowndir="/home/{{user}}"
  fi

  keydir="$prefix/etc/ssh"
  homedir="$prefix/home/{{user}}"

  rm -rf "$root"
  mkdir -pv "$keydir" "$homedir"

  if [ "{{persist}}" = "persist" ]; then
    systemd-machine-id-setup --root="$prefix" --print
  fi

  ssh-keygen -t ed25519 -N "" -f "$keydir/ssh_host_ed25519_key"

  age=$(ssh-to-age -i "$keydir/ssh_host_ed25519_key.pub")
  name="{{host}}_host"
  echo "Age public key for {{host}}: $age"

  cd "$repo"

  if grep -q "^  - &$name " .sops.yaml; then
    sed -i "s|^\(  - &$name \).*|\1$age|" .sops.yaml
  else
    last=$(grep -n '^  - &' .sops.yaml | tail -1 | cut -d: -f1)
    sed -i "${last}a\\  - \&$name $age" .sops.yaml

    last=$(grep -n '^ *- \*' .sops.yaml | tail -1 | cut -d: -f1)
    sed -i "${last}a\\            - *$name" .sops.yaml
  fi

  git diff .sops.yaml
  sops updatekeys -y secrets/secrets.yaml
  sops updatekeys -y secrets/homelab.yaml

  #git commit -m "sops: add {{host}}" -- .sops.yaml secrets/ || true

  git clone "$repo" "$homedir/nixconf"
  git -C "$homedir/nixconf" remote set-url origin "{{url}}"
  git -C "$homedir/nixconf" remote set-url --push origin "{{pushurl}}"

  nixos-anywhere --flake "$repo#{{host}}" \
    --no-kexec \
    --disko-mode mount \
    --target-host root@{{ip}} \
    --extra-files "$root" \
    --chown "$chowndir" 1000:100

  rm -rf "$root"
