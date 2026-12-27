#!/usr/bin/env bash
# Uploads images as attachments on a Forgejo or Gitea pull request and prints "NAME URL" per image.
#
# The forge API calls them issue assets; a pull request shares its number with an issue. The token is read from
# forgejo-cli's key file straight into the request header, so it never reaches stdout or the transcript.
#
# Usage: upload-pr-images.sh [-H host] [-r owner/repo] PR NAME=PATH...
# Host and repo default to the ones in `git remote get-url origin`.
set -euo pipefail

host=""
repo=""
while getopts "H:r:" opt; do
  case "$opt" in
    H) host="$OPTARG" ;;
    r) repo="$OPTARG" ;;
    *) echo "usage: $0 [-H host] [-r owner/repo] PR NAME=PATH..." >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

if [ "$#" -lt 2 ]; then
  echo "usage: $0 [-H host] [-r owner/repo] PR NAME=PATH..." >&2
  exit 2
fi

pr="$1"
shift

# Accepts git@host:owner/repo.git, ssh://git@host[:port]/owner/repo, git+ssh://host/owner/repo, and https URLs.
remote="$(git remote get-url origin)"
path="${remote#*://}"
path="${path#*@}"
remote_host="${path%%[:/]*}"
rest="${path#"$remote_host"}"
if [[ "$rest" =~ ^:[0-9]+/ ]]; then
  rest="/${rest#*/}"
fi
host="${host:-$remote_host}"
if [ -z "$repo" ]; then
  repo="${rest:1}"
  repo="${repo%.git}"
fi

keys="${XDG_DATA_HOME:-$HOME/.local/share}/forgejo-cli/keys.json"
if ! jq -e --arg h "$host" '.hosts[$h].token' "$keys" >/dev/null; then
  echo "no forgejo-cli token for $host in $keys; run 'fj auth login' or pass -H" >&2
  exit 1
fi

api="https://$host/api/v1/repos/$repo/issues/$pr/assets"
for pair in "$@"; do
  name="${pair%%=*}"
  file="${pair#*=}"
  case "$file" in
    *.png) type=image/png ;;
    *.jpg | *.jpeg) type=image/jpeg ;;
    *.webp) type=image/webp ;;
    *.gif) type=image/gif ;;
    *) echo "unsupported image type: $file" >&2; exit 1 ;;
  esac

  query="$(jq -rn --arg n "${name}.${file##*.}" '$n | @uri')"
  url="$(curl -fsS \
    -H "Authorization: token $(jq -r --arg h "$host" '.hosts[$h].token' "$keys")" \
    -F "attachment=@${file};type=${type}" \
    "$api?name=$query" | jq -r '.browser_download_url')"
  echo "$name $url"
done
