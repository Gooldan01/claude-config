#!/bin/sh
# Claude Code status line with progress bars

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
dir=$(basename "$cwd")
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
ctx_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')

# Git branch
branch=""
if [ -n "$cwd" ] && git -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

# make_bar <percent_0_to_100> <width>
make_bar() {
  pct=$1
  width=${2:-10}
  filled=$(LC_ALL=C awk -v p="$pct" -v w="$width" 'BEGIN{printf "%d", int(p*w/100+0.5)}')
  bar="["
  i=0
  while [ "$i" -lt "$filled" ]; do bar="${bar}█"; i=$((i+1)); done
  while [ "$i" -lt "$width" ]; do bar="${bar}░"; i=$((i+1)); done
  bar="${bar}]"
  printf "%s" "$bar"
}

parts=""

[ -n "$dir" ] && parts="$dir"
[ -n "$branch" ] && parts="$parts  $branch"
[ -n "$model" ] && parts="$parts  $model"
[ -n "$effort" ] && parts="$parts  [$effort]"

# Context window progress bar
if [ -n "$ctx_pct" ]; then
  ctx_int=$(LC_ALL=C awk -v p="$ctx_pct" 'BEGIN{printf "%d", int(p+0.5)}')
  ctx_bar=$(make_bar "$ctx_int" 10)
  parts="$parts  ctx ${ctx_bar} ${ctx_int}%"
fi

# 5-hour rate limit bar
if [ -n "$five_hour_pct" ] && [ "$five_hour_pct" != "null" ]; then
  sess_int=$(LC_ALL=C awk -v p="$five_hour_pct" 'BEGIN{printf "%d", int(p+0.5)}')
  sess_bar=$(make_bar "$sess_int" 10)
  sess_display=$(LC_ALL=C awk -v p="$five_hour_pct" 'BEGIN{printf "%.0f", p}')
  parts="$parts  5h ${sess_bar} ${sess_display}%"
fi

printf "%s" "$parts"
