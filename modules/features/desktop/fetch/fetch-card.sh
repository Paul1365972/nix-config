description=${1:?usage: phos-fetch-card <card description as JSON>}
state="${XDG_STATE_HOME:-$HOME/.local/state}/phos"
card="$state/fetch-card.png"

canvas_width=560
canvas_height=588
margin=24
card_width=$((canvas_width - 2 * margin))
card_height=$((canvas_height - 2 * margin))

{
  read -r wallpaper
  read -r skew
  read -r border
  read -r frame
  read -r shadow_x
  read -r shadow_y
  read -r shadow_color
  read -r -a stripes
} < <(
  jq --raw-output '.wallpaper, .skew, .border, .frame, .shadow.x, .shadow.y, .shadow.color, (.stripes | join(" "))' <<< "$description"
)

slant=$(jq --null-input --argjson skew "$skew" "[0, ([\$skew * $card_height, $card_width / 2] | min)] | max | round")
body_width=$((card_width - slant))
left=$margin
top=$margin
right=$((margin + card_width))
bottom=$((margin + card_height))
outline="$((left + slant)),$top $right,$top $((right - slant)),$bottom $left,$bottom"

mkdir --parents "$state"
work=$(mktemp --directory "$state/.fetch-card-XXXXXX")
trap 'rm -rf -- "$work"' EXIT

magick -size "${canvas_width}x${canvas_height}" xc:none -fill white -draw "polygon $outline" "$work/shape.png"

if [[ -n $wallpaper && -r $wallpaper ]]; then
  magick -size "${canvas_width}x${canvas_height}" xc:none \
    \( "${wallpaper}[0]" -auto-orient -resize "${card_width}x${card_height}^" -gravity center -extent "${card_width}x${card_height}" \) \
    -gravity northwest -geometry "+$left+$top" -composite "$work/fill.png"
else
  stripe_polygons=()
  for index in "${!stripes[@]}"; do
    from=$((left + index * body_width / ${#stripes[@]}))
    to=$((left + (index + 1) * body_width / ${#stripes[@]} + 1))
    stripe_polygons+=(-fill "${stripes[$index]}" -draw "polygon $((from + slant)),$top $((to + slant)),$top $to,$bottom $from,$bottom")
  done
  magick -size "${canvas_width}x${canvas_height}" xc:none "${stripe_polygons[@]}" "$work/fill.png"
fi

frame_stroke=()
if ((border > 0)); then
  frame_stroke=(-fill none -stroke "$frame" -strokewidth $((border * 2)) -draw "polygon $outline")
fi
magick "$work/fill.png" "${frame_stroke[@]}" "$work/shape.png" -compose DstIn -composite "$work/framed.png"

if ((shadow_x != 0 || shadow_y != 0)); then
  shadow=(\( +clone -fill "$shadow_color" -colorize 100 -repage "$(printf "%+d%+d" "$shadow_x" "$shadow_y")" \))
else
  shadow=(\( +clone -background "$shadow_color" -shadow 55x7+0+5 \))
fi
magick "$work/framed.png" "${shadow[@]}" -background none -compose DstOver -layers flatten -depth 8 "$work/card.png"

mv --force "$work/card.png" "$card"
