#!/bin/sh
# Generic hook dispatcher for the development-principles plugin.
#
# Invoked by a hook event (currently SessionStart). It reads the event name from
# the JSON payload on stdin, finds every bundled skill whose frontmatter carries
#   metadata:
#     agent-extensions.hook: <this event>
# and emits a directive telling the agent to load and apply those skills.
#
# The script has no hardcoded list of skills or events: adding a pervasive skill
# is a one-line frontmatter tag; routing a skill to a different event is a change
# to its value alone. The set of tagged skills is derived every run.
#
# POSIX sh only — no bashisms, no yq/python. YAML is read with grep/sed, which is
# safe here because the marker is a flat, fixed key we own, not arbitrary YAML.

set -u

# --- locate the skills directory ---------------------------------------------
# Prefer the plugin root the host provides; otherwise derive it from this script
# (so the same script works when wired by Codex, which sets no such variable).
if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ]; then
	root=$CLAUDE_PLUGIN_ROOT
else
	script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 0
	root=$(CDPATH= cd -- "$script_dir/.." && pwd) || exit 0
fi
skills_dir=$root/skills
[ -d "$skills_dir" ] || exit 0

# --- canonicalize event names so SessionStart == session-start ---------------
canon() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9'; }

# --- read stdin payload and extract the event name ---------------------------
payload=$(cat)
event=$(printf '%s' "$payload" \
	| sed -n 's/.*"hook_event_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
	| head -n1)
[ -n "$event" ] || exit 0
want=$(canon "$event")
[ -n "$want" ] || exit 0

# --- enumerate skills tagged for this event ----------------------------------
names=
for f in "$skills_dir"/*/SKILL.md; do
	[ -f "$f" ] || continue
	val=$(sed -n 's/^[[:space:]]*agent-extensions\.hook:[[:space:]]*//p' "$f" | head -n1)
	val=$(printf '%s' "$val" | tr -d '"' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
	[ -n "$val" ] || continue
	[ "$(canon "$val")" = "$want" ] || continue
	name=$(basename "$(dirname "$f")")
	if [ -z "$names" ]; then
		names=$name
	else
		names="$names, $name"
	fi
done
[ -n "$names" ] || exit 0

# --- emit the load directive as additionalContext ----------------------------
# The message deliberately contains no double quotes or backslashes so the JSON
# below stays valid without an escaping pass.
msg="Development principles (agent-extensions) are in effect for this session. Before proceeding with any work, load and apply these skills as standing, always-in-effect engineering posture -- treat them as active rules for how work is designed, built, and shipped, not optional references: $names."

printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' "$event" "$msg"
