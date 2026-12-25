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
# Model a clean machine using only the six distributable directories.
# No repository AGENTS.md, templates, personal rules or source-tree symlinks.
bundle="$(cd "$tmp" && pwd -P)/bundle"
mkdir -p "$bundle/skills" "$tmp/fresh home"
for name in delivery-workflow acceptance-qa bug-record root-cause-investigation release-delivery requirements-analysis; do
 cp -R "$root/skills/$name" "$bundle/skills/"
done
[ -z "$(find "$bundle" -type l -print)" ]
(
 export HOME="$tmp/fresh home" XDG_CONFIG_HOME="$tmp/fresh config"
 cd "$tmp/elsewhere"
 sh "$root/scripts/install.sh" install --source "$bundle" --agent shared
 installed="$HOME/.agents/skills"
 [ ! -e "$HOME/.codex/AGENTS.md" ]
 [ ! -e "$XDG_CONFIG_HOME/agent-playbook/standards" ]
 cmp "$installed/delivery-workflow/agents.yaml" "$XDG_CONFIG_HOME/agent-playbook/agents.yaml"
 for resource in requirements-analysis/references/requirements-template.md \
   delivery-workflow/references/agent-selection.md \
   delivery-workflow/references/requirement-status.md \
   delivery-workflow/references/handoff-contracts.md \
   delivery-workflow/references/standards-discovery.md; do
  [ -s "$installed/$resource" ] || { echo "Missing installed resource: $resource" >&2; exit 1; }
 done
 # Resolve relative Markdown file links from each installed document.
 find "$bundle/skills" -name '*.md' -type f -print > "$tmp/documents"
 while IFS= read -r document; do
  awk '{ line=$0; while (match(line, /\]\([^)]+\)/)) {
   print substr(line, RSTART+2, RLENGTH-3); line=substr(line, RSTART+RLENGTH)
  } }' "$document" > "$tmp/links"
  while IFS= read -r target; do
   case "$target" in https://*|http://*|\#*) continue;; esac
   file=$(dirname "$document")/${target%%#*}
   [ -s "$file" ] || { echo "Unresolved link in $document: $target" >&2; exit 1; }
   case "$(cd "$(dirname "$file")" && pwd -P)/" in
    "$bundle"/skills/*) ;;
    *) echo "Link leaves the bundle: $target" >&2; exit 1;;
   esac
  done < "$tmp/links"
 done < "$tmp/documents"
 # Updates to shared instructions must reach an existing link without touching user rules.
 mkdir "$XDG_CONFIG_HOME/agent-playbook/standards"
 printf 'team-only\n' > "$XDG_CONFIG_HOME/agent-playbook/standards/local.md"
 ref=delivery-workflow/references/standards-discovery.md
 printf 'updated resource\n' > "$bundle/skills/$ref"
 [ "$(cat "$installed/$ref")" = "updated resource" ]
 [ "$(cat "$XDG_CONFIG_HOME/agent-playbook/standards/local.md")" = "team-only" ]
)
printf '%s\n' 'Installation, preservation, conflict, migration and standalone resource checks passed.'
