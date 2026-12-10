dry_run=
verbose=
while [[ $# -gt 0 ]]; do
  case $1 in
    --dry-run) dry_run=1 ;;
    --verbose) verbose=1 ;;
    *) break ;;
  esac
  shift
done
state_path=$1
shift

work_directory=$(mktemp -d)
state_candidate=
trap 'rm -rf -- "$work_directory"; [[ -z $state_candidate ]] || rm -f -- "$state_candidate"' EXIT

query() {
  jaq -L "$removed_settings_library" "include \"removed-settings\"; $1" "${@:2}"
}

read_settings() {
  local format=$1 reader=$2 file=$3
  if [[ -n $reader ]]; then
    "$reader" "$file"
  elif [[ $format == json ]]; then
    jaq -c . "$file"
  else
    jaq --from "$format" -c . "$file"
  fi
}

write_settings() {
  local format=$1
  if [[ $format == json ]]; then
    cat
  else
    jaq --to "$format" .
  fi
}

prune_file() (
  display_path=$1
  format=$2
  reader=$3
  pending=$4

  settings_path=$display_path
  was_symlink=
  if [[ -L $display_path ]]; then
    was_symlink=1
    if ! settings_path=$(readlink -f -- "$display_path"); then
      echo "Cannot resolve settings at '$display_path'; leaving the symlink unchanged." >&2
      exit 1
    fi
  fi
  case $settings_path in
    "$store_directory"/*) exit 0 ;;
  esac
  if [[ ! -s $settings_path ]]; then
    exit 0
  fi

  file_directory=$(mktemp -d "$work_directory/file.XXXXXX")
  snapshot_path=$file_directory/${display_path##*/}
  cp --preserve=mode -- "$settings_path" "$snapshot_path"
  if ! read_settings "$format" "$reader" "$snapshot_path" > "$file_directory/dynamic.json" \
    || [[ ! -s $file_directory/dynamic.json ]]; then
    echo "Could not parse settings at '$display_path'; refusing to remove settings no longer declared." >&2
    exit 1
  fi
  query 'pruned_document($dynamic; $pending[0])' -n \
    --slurpfile dynamic "$file_directory/dynamic.json" \
    --slurpfile pending "$pending" > "$file_directory/pruned.json"
  if [[ ! -s $file_directory/pruned.json ]]; then
    exit 0
  fi
  if [[ -n $dry_run ]]; then
    echo "Would remove settings no longer declared from $display_path"
    exit 0
  fi
  if [[ -n $verbose ]]; then
    echo "Removing settings no longer declared from $display_path"
  fi
  candidate_path=
  trap '[[ -z $candidate_path ]] || rm -f -- "$candidate_path"' EXIT
  candidate_path=$(mktemp "$settings_path.candidate.XXXXXX")
  write_settings "$format" < "$file_directory/pruned.json" > "$candidate_path"
  chmod --reference="$snapshot_path" -- "$candidate_path"

  conflict=
  if [[ -n $was_symlink ]]; then
    if [[ ! -L $display_path ]] || [[ "$(readlink -f -- "$display_path")" != "$settings_path" ]]; then
      conflict=1
    fi
  elif [[ -L $display_path ]]; then
    conflict=1
  fi
  if [[ -L $settings_path ]] \
    || ! cmp -s -- "$snapshot_path" "$settings_path" \
    || [[ "$(stat -c '%a' -- "$settings_path")" != "$(stat -c '%a' -- "$snapshot_path")" ]]; then
    conflict=1
  fi
  if [[ -n $conflict ]]; then
    echo "Settings at '$display_path' changed during activation; keeping the newer file." >&2
    exit 1
  fi

  # rename(2) fails with EBUSY on a bind-mounted file, which is then written in place like Home Manager's merger does.
  if mv -fT -- "$candidate_path" "$settings_path" 2> /dev/null; then
    candidate_path=
  else
    cat -- "$candidate_path" > "$settings_path"
  fi
)

touch "$work_directory/declarations.jsonl"
for declaration in "$@"; do
  printf '%s' "$declaration" > "$work_directory/declaration.json"
  format=$(jaq -r .format "$work_directory/declaration.json")
  reader=$(jaq -r '.reader // ""' "$work_directory/declaration.json")
  settings_file=$(jaq -r .settings "$work_directory/declaration.json")
  if ! read_settings "$format" "$reader" "$settings_file" > "$work_directory/settings.json"; then
    echo "Could not parse declared settings at '$settings_file'." >&2
    exit 1
  fi
  jaq -c --slurpfile settings "$work_directory/settings.json" '.settings = $settings[0]' \
    "$work_directory/declaration.json" >> "$work_directory/declarations.jsonl"
done
query 'group_declarations' -s -c "$work_directory/declarations.jsonl" > "$work_directory/current.json"

if [[ -e $state_path ]]; then
  if ! jaq -c 'if .version == 1 then .files else error("unknown state version") end' \
    "$state_path" > "$work_directory/previous.json"; then
    echo "Could not read the declarations last applied to mutable settings from '$state_path'." >&2
    exit 1
  fi
else
  echo '{}' > "$work_directory/previous.json"
fi

query 'pending_files($previous[0]; $current[0])' -n -c \
  --slurpfile previous "$work_directory/previous.json" \
  --slurpfile current "$work_directory/current.json" > "$work_directory/pending.jsonl"
while IFS= read -r -u 3 pending; do
  printf '%s\n' "$pending" > "$work_directory/pending.json"
  prune_file "$(jaq -r .path "$work_directory/pending.json")" \
    "$(jaq -r .format "$work_directory/pending.json")" \
    "$(jaq -r '.reader // ""' "$work_directory/pending.json")" \
    "$work_directory/pending.json"
done 3< "$work_directory/pending.jsonl"

if [[ -n $dry_run ]]; then
  exit 0
fi
if [[ "$(cat "$work_directory/current.json")" == '{}' ]]; then
  rm -f -- "$state_path"
  exit 0
fi
jaq --slurpfile current "$work_directory/current.json" -n '{version: 1, files: $current[0]}' \
  > "$work_directory/state.json"
if ! cmp -s -- "$work_directory/state.json" "$state_path"; then
  mkdir -p -- "$(dirname -- "$state_path")"
  state_candidate=$(mktemp "$state_path.XXXXXX")
  cp -- "$work_directory/state.json" "$state_candidate"
  mv -fT -- "$state_candidate" "$state_path"
  state_candidate=
fi
