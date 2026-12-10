def leaf_paths:
  if type == "object" and length > 0 then
    to_entries[] | [.key] + (.value | leaf_paths)
  else
    []
  end;

def declares($path):
  if ($path | length) == 0 then
    true
  elif type == "object" then
    has($path[0]) and (.[$path[0]] | declares($path[1:]))
  else
    true
  end;

def holds($path; $value):
  if ($path | length) == 0 then
    . == $value
  elif type == "object" and has($path[0]) then
    .[$path[0]] | holds($path[1:]; $value)
  else
    false
  end;

def removed_paths($current):
  leaf_paths | select(length > 0) | select(. as $path | $current | declares($path) | not);

def combine($settings):
  if type == "object" and ($settings | type) == "object" then
    . * $settings
  else
    $settings
  end;

def group_declarations:
  reduce .[] as $declaration ({};
    .[$declaration.path] |= (
      if . == null then
        $declaration | del(.path)
      else
        .settings |= combine($declaration.settings)
      end
    )
  );

def pending_files($previous; $current):
  ($previous + $current | keys[]) as $path
  | ($previous[$path].settings // {}) as $was
  | ($current[$path].settings // {}) as $is
  | select($was | isempty(removed_paths($is)) | not)
  | ($current[$path] // $previous[$path]) as $file
  | {path: $path, format: $file.format, reader: $file.reader, previous: $was, current: $is};

def remove_emptied_parents($path; $current):
  reduce range(($path | length) - 1; 0; -1) as $length (.;
    $path[:$length] as $parent
    | if getpath($parent) == {} and ($current | declares($parent) | not) then
        delpaths([$parent])
      else
        .
      end
  );

def prune($previous; $current):
  reduce ($previous | removed_paths($current)) as $path (.;
    if holds($path; $previous | getpath($path)) then
      delpaths([$path]) | remove_emptied_parents($path; $current)
    else
      .
    end
  );

def pruned_document($dynamic; $pending):
  if ($dynamic | length) != 1 then
    error("expected exactly one JSON value")
  else
    $dynamic[0] as $document
    | ($document | prune($pending.previous; $pending.current)) as $pruned
    | if $pruned == $document then empty else $pruned end
  end;
