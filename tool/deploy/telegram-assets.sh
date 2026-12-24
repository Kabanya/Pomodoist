#!/usr/bin/env bash
# Executed over SSH. Arguments are the mode, three digests and the ordered Mini
# App filenames. The archive is supplied on stdin only in publish mode.
set -euo pipefail
mode=$1 config=$2 previous=$3 release=$4
shift 4
root=/usr/share/nginx/html
fail() { echo "$*" >&2; exit 1; }
[[ $mode == check || $mode == publish ]] || fail 'Invalid update mode.'
[[ ${!#} == index.html ]] || fail 'Publish the entry point last.'
for name in "$@"; do
  [[ $name =~ ^[a-zA-Z0-9_-]+\.(js|css|html)$ ]] || fail 'Unexpected file name.'
done

# Container IDs change on each rollout. A matching public runtime configuration
# distinguishes production from staging, even on a host running the same image.
targets=()
while read -r id image; do
  [[ $image == ghcr.io/kabanya/pomodoist-web[:@]* ]] || continue
  digest=$(docker exec "$id" sha256sum "$root/config.js")
  if [[ ${digest%% *} == "$config" ]]; then targets+=("$id"); fi
done < <(docker ps --filter health=healthy --format '{{.ID}} {{.Image}}')
[[ ${#targets[@]} == 1 ]] || fail 'Expected exactly one healthy production web container.'
cid=${targets[0]}
base=/var/backups/pomodoist
if [[ $mode == publish ]]; then
  umask 077
  mkdir -p "$base"
  exec 9<"$base"
  flock -n 9 || fail 'Another Telegram update is in progress.'
fi
current=$(docker exec -w "$root/telegram" "$cid" sh -ec '
  for name in "$@"; do
    if [ -f "$name" ]; then sha256sum "$name"; else printf "missing  %s\n" "$name"; fi
  done
' telegram-assets "$@" | sha256sum)
[[ ${current%% *} == "$previous" ]] || fail 'Live assets changed during the update. Run the check again.'
echo "Verified production web container $cid."
if [[ $mode == check || $previous == "$release" ]]; then exit 0; fi

backup=$(mktemp -d "$base/telegram-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXXXX")
docker cp "$cid:$root/telegram" "$backup/previous"
echo "Previous Mini App saved in $backup/previous" >&2
mkdir "$backup/release"
cd "$backup/release"
tar --no-same-owner -xf - -- "$@"
sha256sum "$@" > "$backup/release.sha256"
digest=$(sha256sum "$backup/release.sha256")
[[ ${digest%% *} == "$release" ]] || fail 'Uploaded files differ from the build.'

# Verify the staged bytes before replacing any asset. Restore the old files
# on a failed move or checksum mismatch. The web runtime config stays intact.
tar -cf - -- "$@" | docker exec -i -w "$root/telegram" "$cid" sh -ec '
  expected=$1
  shift
  temp=$(mktemp -d)
  trap "rm -rf \"$temp\"" EXIT
  mkdir "$temp/old" "$temp/new"
  tar --no-same-owner -xf - -C "$temp/new"
  check_files() {
    actual=$(sha256sum "$@" | sha256sum)
    test "${actual%% *}" = "$expected"
  }
  (cd "$temp/new"; chmod 644 "$@"; check_files "$@")
  restore() {
    for name in "$@"; do
      if [ -f "$temp/old/$name" ]; then cp "$temp/old/$name" .; else rm -f "$name"; fi
    done
    exit 1
  }
  for name in "$@"; do
    if [ -f "$name" ]; then cp "$name" "$temp/old/"; fi
  done
  for name in "$@"; do
    mv -f "$temp/new/$name" "$name" || restore "$@"
  done
  check_files "$@" || restore "$@"
' telegram-assets "$release" "$@"
echo "Published Mini App. Backup: $backup/previous"
