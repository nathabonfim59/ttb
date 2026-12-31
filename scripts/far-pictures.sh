#!/usr/bin/env bash
# The pictures of the home page with other machines, and of ttb in a terminal, played by looks.sh in its made-up projects.
# Needs xterm too. The machines are a stand-in for ssh and a server for each:
#   Z=2 SCENE=far-pictures.sh CONF='"font_family": "JetBrains Mono", "ui_font_family": "Open Sans"' \
#     scripts/looks.sh bin/ttb PICTURES-FOLDER dark|light 2400x1480
[ -n "${pics:-}" ] || { echo "looks.sh plays this, see above"; exit 2; }
MANUAL=1 . "$here/site-pictures.sh"
over() { TTB_SOCKET="$dir/far-$1/s.sock" "$t" "${@:2}"; }
trap 'over devbox server stop >/dev/null 2>&1; over gpu server stop >/dev/null 2>&1; "$t" server stop >/dev/null 2>&1; kill ${term:-} $win $wm $x 2>/dev/null; wait 2>/dev/null; rm -rf "$dir"' EXIT
cat > "$fake/bin/ssh" <<S
#!/bin/bash
[ "\$1" = -G ] && exit 0
[ "\$1" = -S ] && [ "\$2" = -O ] && exit 1
case "\$*" in *devbox*) m=devbox;; *gpu*) m=gpu;; *) echo "no route to host" >&2; exit 255;; esac
case "\${@: -1}" in
  *bridge*) TTB_SOCKET="$dir/far-\$m/s.sock" exec "$t" server bridge;;
  *"ls --json"*) TTB_SOCKET="$dir/far-\$m/s.sock" exec "$t" ls --json;;
  *) exit 1;;
esac
S
chmod +x "$fake/bin/ssh"; ln -sf "$t" "$fake/bin/ttb"
c="$dir/work/api"; d="$dir/work/ranking"; mkdir -m 700 "$dir/far-devbox" "$dir/far-gpu"; mkdir -p "$c" "$d"
for r in "$c" "$d"; do git -C "$r" init -q -b main; echo x > "$r/README.md"; git -C "$r" add -A; git -C "$r" commit -qm Start; done
over devbox new "$c" --name api >/dev/null; over devbox new "$c" --name staging >/dev/null; over gpu new "$d" --name training >/dev/null
f=$(over devbox pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
over devbox send "%$f" "clear; cat $dir/log; exec sleep 900" --enter
f=$(over gpu pane ls --all --json | grep -o '"pane":[0-9]*' | head -1 | cut -d: -f2)
printf 'epoch 11  loss 0.412  ndcg 0.681\nepoch 12  loss 0.397  ndcg 0.688\nepoch 13  loss 0.389  ndcg 0.690\nepoch 14  loss 0.371  ndcg 0.697\n' > "$dir/epochs"
over gpu send "%$f" "clear; cat $dir/epochs; exec sleep 900" --enter
"$t" machine rm build >/dev/null; "$t" machine add devbox sam@devbox.example >/dev/null; "$t" machine add gpu sam@gpu.example >/dev/null
"$t" new "$dir/work" --name writing >/dev/null; k alt+4; k alt+5; sleep 0.5
# A machine is asked by the switcher once it was used.
for m in devbox gpu; do k ctrl+shift+o; w "@$m "; k Return; sleep 2.5; k Escape; done
k ctrl+shift+o; sleep 2; shot switcher; k Escape
# The same workspace in a terminal, which takes it over from the window.
if [ "$theme" = dark ]; then n=dark; else n=light; fi
# The terminal has the colors of the theme, as one would set it up.
read -r bg fg _ sixteen < <(grep -oP "^$n\|[^|]*\|\K.*" "$here/../client/theme.blood"); i=0; colors=(); for v in $sixteen; do colors+=(-xrm "XTerm*color$i: #$v"); i=$((i + 1)); done

COLORTERM=truecolor TERM=xterm-256color xterm -b 0 -bw 0 -fa 'JetBrains Mono' -fs 10 -bg "#$bg" -fg "#$fg" -cr "#$fg" "${colors[@]}" -xrm 'XTerm*directColor: true' -xrm 'XTerm*allowBoldFonts: true' -xrm 'XTerm*scaleHeight: 1.08' -geometry 200x60+0+0 -e "$t" attach shop >"$dir/term.log" 2>&1 & term=$!
sleep 1.5; id=$(xdotool search --class xterm | tail -1); xdotool windowsize "$id" $((${size%x*} * 4 / 5)) $((${size#*x} * 4 / 5)); xdotool windowmove "$id" 0 0; xdotool windowraise "$id"; xdotool windowfocus "$id"; sleep 1.5
k ctrl+b; k g; sleep 1.5; shot terminal
echo "$(ls "$pics" | grep -c "^$theme-") pictures"; cat "$dir/win.log" "$dir/term.log" | tail -5
