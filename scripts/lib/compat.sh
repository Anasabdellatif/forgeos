#!/usr/bin/env bash
# Portability layer for the POSIX half. Sourced, never executed.
#
# Usage:  . "$REPO_ROOT/scripts/lib/compat.sh"
#
# Stock macOS ships bash 3.2 and a BSD userland. The scripts were written against bash 4+ and GNU
# coreutils, and four things they rely on do not exist there:
#
#   mapfile            bash 4.0   -> a function of the same name, defined only when the builtin is absent
#   declare -A         bash 4.0   -> map_set / map_get / map_has / map_keys over two parallel arrays
#   ${var,,}           bash 4.0   -> compat_lower
#   sha256sum          GNU        -> compat_sha256, which falls back to shasum and then openssl
#
# On bash 4+ with GNU tools every helper resolves to the native tool, so the proven platforms run
# what they always ran. Nothing here changes a script's output; it only makes the same output
# reachable on a shell that lacks the builtin.
#
# NOT handled here, on purpose: bash before 4.4 treats "${empty[@]}" as an unbound variable under
# `set -u`. No function can hide that -- the expansion fails before any function runs -- so every
# call site that may see an empty array spells it ${arr[@]+"${arr[@]}"} instead.

# --- mapfile ------------------------------------------------------------------------------------
#
# Supports exactly the two forms this repository uses: `mapfile -t NAME` and
# `mapfile -O <origin> -t NAME`. Anything else is refused out loud rather than silently misread.
if ! type mapfile >/dev/null 2>&1; then
  mapfile() {
    local __mf_origin=0 __mf_strip=0 __mf_line __mf_i __mf_name
    while [ $# -gt 1 ]; do
      case "$1" in
        -t) __mf_strip=1; shift ;;
        -O) __mf_origin="$2"; shift 2 ;;
        *)  echo "compat mapfile: unsupported option '$1'" >&2; return 2 ;;
      esac
    done
    __mf_name="${1:-}"
    if [ -z "$__mf_name" ] || [ "$__mf_strip" -ne 1 ]; then
      echo 'compat mapfile: only "mapfile [-O n] -t NAME" is supported' >&2
      return 2
    fi
    # Like the builtin: without -O the array is cleared first; with -O it is appended to in place.
    [ "$__mf_origin" -eq 0 ] && eval "${__mf_name}=()"
    __mf_i="$__mf_origin"
    while IFS= read -r __mf_line || [ -n "$__mf_line" ]; do
      eval "${__mf_name}[\$__mf_i]=\$__mf_line"
      __mf_i=$((__mf_i + 1))
    done
  }
fi

# --- Maps ---------------------------------------------------------------------------------------
#
# A string-keyed map without `declare -A`. Keys and values may contain any character except a
# newline. Lookup is a linear scan in pure bash: no fork per lookup, and the maps here hold a few
# hundred paths at most.
#
#   map_new  NAME            create or empty the map
#   map_set  NAME key value
#   map_get  NAME key        value in $REPLY (empty when absent); returns 1 when absent
#   map_has  NAME key
#   map_keys NAME            one key per line, insertion order

map_new() { eval "__map_${1}_k=(); __map_${1}_v=()"; }

__map_index() {   # __map_index NAME key -> index in $__map_i, returns 1 when absent
  local __n __j=0
  eval "__n=\${#__map_${1}_k[@]}"
  while [ "$__j" -lt "$__n" ]; do
    eval "[ \"\${__map_${1}_k[\$__j]}\" = \"\$2\" ]" && { __map_i="$__j"; return 0; }
    __j=$((__j + 1))
  done
  return 1
}

map_set() {
  local __map_i
  if __map_index "$1" "$2"; then
    eval "__map_${1}_v[\$__map_i]=\$3"
  else
    eval "__map_i=\${#__map_${1}_k[@]}"
    eval "__map_${1}_k[\$__map_i]=\$2; __map_${1}_v[\$__map_i]=\$3"
  fi
}

map_get() {
  local __map_i
  REPLY=''
  __map_index "$1" "$2" || return 1
  eval "REPLY=\${__map_${1}_v[\$__map_i]}"
}

map_has() { local __map_i; __map_index "$1" "$2"; }

map_keys() {
  local __n __j=0
  eval "__n=\${#__map_${1}_k[@]}"
  while [ "$__j" -lt "$__n" ]; do
    eval "printf '%s\n' \"\${__map_${1}_k[\$__j]}\""
    __j=$((__j + 1))
  done
}

# --- Small tools --------------------------------------------------------------------------------

compat_lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# compat_sha256 <file> -> the lowercase hex digest, or nothing when the file cannot be read or no
# tool exists. Capability, not presence: a sha256sum that cannot hash an empty stream is skipped.
# The choice is made once and remembered -- sync hashes every portable file, twice.
__compat_sha_tool=''
compat_sha256() {
  if [ -z "$__compat_sha_tool" ]; then
    if command -v sha256sum >/dev/null 2>&1 && printf '' | sha256sum >/dev/null 2>&1; then
      __compat_sha_tool='sha256sum'
    elif command -v shasum >/dev/null 2>&1 && printf '' | shasum -a 256 >/dev/null 2>&1; then
      __compat_sha_tool='shasum'
    elif command -v openssl >/dev/null 2>&1 && printf '' | openssl dgst -sha256 >/dev/null 2>&1; then
      __compat_sha_tool='openssl'
    else
      __compat_sha_tool='none'
    fi
  fi
  [ -f "$1" ] || return 0
  case "$__compat_sha_tool" in
    sha256sum) sha256sum "$1" 2>/dev/null | cut -d' ' -f1 ;;
    shasum)    shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1 ;;
    openssl)   openssl dgst -sha256 "$1" 2>/dev/null | awk '{print tolower($NF)}' ;;
  esac
}

# compat_epoch <iso-8601 date or timestamp> -> seconds since the epoch, or nothing. GNU date reads
# the string with -d; BSD date needs the format spelled out, so the shapes git prints are tried in
# turn. An unreadable date yields nothing rather than a guess.
compat_epoch() {
  local t
  if t="$(date -d "$1" +%s 2>/dev/null)" && [ -n "$t" ]; then printf '%s\n' "$t"; return 0; fi
  local s="$1" fmt
  # BSD strptime wants +0200, not +02:00; and Z is +0000.
  case "$s" in
    *Z) s="${s%Z}+0000" ;;
    *[+-][0-9][0-9]:[0-9][0-9]) s="${s%:*}${s##*:}" ;;
  esac
  for fmt in '%Y-%m-%dT%H:%M:%S%z' '%Y-%m-%d %H:%M:%S %z' '%Y-%m-%dT%H:%M:%S' '%Y-%m-%d %H:%M:%S' '%Y-%m-%d'; do
    if t="$(date -j -f "$fmt" "$s" +%s 2>/dev/null)" && [ -n "$t" ]; then printf '%s\n' "$t"; return 0; fi
  done
  return 1
}

# compat_physical <absolute path> -> the same path with symlinks resolved and slashes collapsed.
# The file need not exist: the deepest existing directory is resolved and the rest is re-attached.
#
# The gates decide by asking "is this file under the project root?" with a string prefix. Two
# spellings of one location defeat that: on macOS /tmp and /var are symlinks into /private, and
# $TMPDIR ends in a slash, so a payload naming /private/var/x//src/app.js is the project's own
# file and matched nothing. A gate that a spelling can walk around is not a gate. A path that
# cannot be resolved is returned unchanged, which is the comparison the gates made before.
compat_physical() {
  local p="$1" rest='' base d
  # Only a rooted POSIX path is resolved. A drive-letter path (C:/...) is left exactly as given.
  case "$p" in /*) ;; *) printf '%s\n' "$p"; return 0 ;; esac
  while [ -n "$p" ] && [ ! -d "$p" ]; do
    base="${p##*/}"
    [ -n "$base" ] && rest="/$base$rest"
    case "$p" in
      */*) p="${p%/*}" ;;
      *)   p='' ;;
    esac
  done
  [ -n "$p" ] || p='/'
  if d="$(cd -P "$p" 2>/dev/null && pwd -P)" && [ -n "$d" ]; then
    [ "$d" = '/' ] && d=''
    printf '%s\n' "${d}${rest:-/}" | sed 's|\(.\)/$|\1|'
  else
    printf '%s\n' "$1"
  fi
}
