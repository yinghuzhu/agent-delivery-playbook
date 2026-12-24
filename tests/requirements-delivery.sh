#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/requirements-delivery.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
export HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config"
mkdir -p "$HOME" "$tmp/elsewhere"
dest="$tmp/skills"
(cd "$tmp/elsewhere" && sh "$root/scripts/install.sh" install --source "$root" --dest "$dest")
for name in delivery-workflow acceptance-qa bug-record root-cause-investigation release-delivery requirements-analysis; do
 [ "$(readlink "$dest/$name")" = "$root/skills/$name" ]
done
[ ! -e "$dest/evidence-research" ]
printf 'personal: preserved\n' > "$XDG_CONFIG_HOME/agent-playbook/agents.yaml"
cp "$XDG_CONFIG_HOME/agent-playbook/agents.yaml" "$tmp/before"
(cd "$tmp/elsewhere" && sh "$root/scripts/install.sh" install --source "$root" --dest "$dest")
cmp "$tmp/before" "$XDG_CONFIG_HOME/agent-playbook/agents.yaml"
for mode in dir link; do
 conflict="$tmp/conflict-$mode"
 mkdir -p "$conflict"
 if [ "$mode" = dir ]; then mkdir "$conflict/requirements-analysis"; printf sentinel > "$conflict/requirements-analysis/sentinel"; else ln -s "$tmp/other" "$conflict/requirements-analysis"; fi
 if XDG_CONFIG_HOME="$tmp/no-config-$mode" sh "$root/scripts/install.sh" install --source "$root" --dest "$conflict"; then exit 1; fi
 [ ! -e "$conflict/delivery-workflow" ]
 [ ! -e "$tmp/no-config-$mode" ]
 if [ "$mode" = dir ]; then [ "$(cat "$conflict/requirements-analysis/sentinel")" = sentinel ]; else [ "$(readlink "$conflict/requirements-analysis")" = "$tmp/other" ]; fi
done
old="$tmp/old"
mkdir -p "$old"
for name in delivery-workflow acceptance-qa bug-record root-cause-investigation release-delivery; do ln -s "$root/skills/$name" "$old/$name"; done
sh "$root/scripts/install.sh" install --source "$root" --dest "$old"
[ "$(readlink "$old/requirements-analysis")" = "$root/skills/requirements-analysis" ]
cmp "$tmp/before" "$XDG_CONFIG_HOME/agent-playbook/agents.yaml"
for f in skills/requirements-analysis/references/requirements-template.md skills/delivery-workflow/references/requirement-status.md; do [ -s "$root/$f" ]; done
printf '%s\n' 'Installation, preservation, conflict, migration, and template checks passed.'
