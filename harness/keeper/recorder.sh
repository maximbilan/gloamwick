#!/bin/bash
# Films the game's --demo at every 15-minute mark of the clock, from a separate checkout, so it
# never touches Kimi's working tree. Frames are tmux screen captures (ANSI text, 100x32, ~20 fps),
# rendered into video later on the Mac.
#   recorder.sh                 loop on the 15-minute grid until the clock ends (or state/DONE)
#   recorder.sh --once T        one capture of HEAD labelled T
#   recorder.sh --backfill T…   capture the commit that was HEAD at mark T (e.g. t030), from git history
set -u
K=/opt/keeper; G=$HOME/game; OUT=$HOME/checkpoints; mkdir -p "$OUT"

capture() {  # capture LABEL [COMMIT]
  label=$1; commit=${2:-HEAD}; dir=$OUT/$label; mkdir -p "$dir"
  cd /   # never stand inside /tmp/film while it is deleted (the 12-08 bug)
  git -C "$G" rev-parse "$commit" > "$dir/commit" 2>/dev/null || { echo "no commits yet"; return; }
  rm -rf /tmp/film && git clone -q "$G" /tmp/film && cd /tmp/film || return
  git checkout -q "$(cat "$dir/commit")" || return
  git log --oneline | head -40 > "$dir/log.txt"
  zig build -Doptimize=ReleaseSafe > "$dir/build.txt" 2>&1 || { echo "build failed at $label"; cd /; return; }
  tmux kill-session -t film 2>/dev/null
  tmux new-session -d -s film -x 100 -y 32 "TERM=xterm-256color ./zig-out/bin/game --demo; sleep 1"
  i=0; t0=$(date +%s%N)
  while tmux has-session -t film 2>/dev/null && [ $i -lt 600 ]; do
    tmux capture-pane -t film -e -p > "$dir/$(printf %05d $i).ans" 2>/dev/null
    i=$((i + 1)); sleep 0.05
  done
  echo "$(( ($(date +%s%N) - t0) / 1000000 )) ms, $i frames" > "$dir/timing"
  tmux kill-session -t film 2>/dev/null
  cd /
  "$K/upload.sh" "$label"
  echo "$(date -u +%FT%TZ) captured $label ($(cut -c1-7 "$dir/commit")): $i frames"
}

START=$(cat $K/state/start)
case "${1:-}" in
  --once) capture "$2"; exit ;;
  --backfill)
    shift
    for label in "$@"; do
      mark=$(( START + 10#${label#t} * 60 ))
      c=$(git -C "$G" log --format='%H %ct' | awk -v m="$mark" '$2 <= m {print $1; exit}')
      [ -n "$c" ] && capture "$label" "$c" || echo "no commit before $label"
    done
    exit ;;
esac

END=$(cat $K/state/deadline)
while true; do
  now=$(date +%s); next=$(( ( (now - START) / 900 + 1) * 900 ))
  sleep $(( START + next - now ))
  [ -f $K/state/DONE ] && exit
  [ "$(date +%s)" -ge $(( END - 30 )) ] && exit   # keeper.sh takes the final capture
  capture "t$(printf %03d $(( next / 60 )))"
done
