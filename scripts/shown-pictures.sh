# Pictures of an agent that shows a picture in its terminal, and of the setting for those of other machines. The agent is a
# stand-in that asks for the name of the terminal first, as Claude Code does, and shows none where it doesn't know it.
# With the fonts of the manual (see docs-pictures.sh) its pictures come from here too. Needs ImageMagick. Usage: SCENE=scripts/shown-pictures.sh scripts/looks.sh bin/ttb PICTURES-FOLDER [dark|light]
"$t" tab rename "$("$t" tab ls --json | grep -o '"id":[0-9]*' | cut -d: -f2 | head -1)" "Checkout page" >/dev/null 2>&1
# The page it looks at: three steps that stand too close, a form and its button.
box() { printf 'fill %s stroke %s roundrectangle %s ' "$1" "$2" "$3"; }; txt() { printf "stroke none fill %s font-size %s text %s '%s' " "$1" "$2" "$3" "$4"; }
convert -size 992x640 xc:'#f6f5f1' -font "$(fc-match -f '%{file}' 'Open Sans')" -draw "$(box white white '0,0 992,72 0,0'; txt '#22313f' 26 '40,46' Storefront; txt '#22313f' 34 '40,140' Checkout
box '#2f6f8f' '#2f6f8f' '40,172 146,204 6,6'; box '#dfe6ea' '#dfe6ea' '148,172 254,204 6,6'; box '#dfe6ea' '#dfe6ea' '256,172 362,204 6,6'; txt white 24 '43,197' '1 Address'; txt '#52636f' 24 '150,197' '2 Delivery'; txt '#52636f' 22 '258,196' '3 Payment'
box white '#c9d2d8' '40,240 580,300 8,8'; txt '#7b8a94' 20 '60,277' Name; box white '#c9d2d8' '40,320 580,380 8,8'; txt '#7b8a94' 20 '60,357' Street; box white '#c9d2d8' '40,400 300,460 8,8'; txt '#7b8a94' 20 '60,437' Postcode; box white '#c9d2d8' '320,400 580,460 8,8'; txt '#7b8a94' 20 '340,437' City
box '#e0803a' '#e0803a' '40,500 260,560 8,8'; txt white 22 '88,538' Continue
box white '#e3e1da' '640,120 952,420 10,10'; txt '#22313f' 24 '664,164' 'Your cart'; txt '#52636f' 20 '664,214' 'Tea pot'; txt '#52636f' 20 '870,214' '32.00'; txt '#52636f' 20 '664,254' 'Two cups'; txt '#52636f' 20 '870,254' '18.00'; txt '#52636f' 20 '664,294' Delivery; txt '#52636f' 20 '880,294' '4.90'; txt '#22313f' 24 '664,364' Total; txt '#22313f' 24 '862,364' '54.90')" "$dir/work/checkout.png"
cat > "$dir/work/agent.py" <<'P'
import base64, os, select, sys, termios, tty
old = termios.tcgetattr(0); tty.setraw(0); os.write(1, b"\033[>0q\033[5n"); got = b""
while select.select([0], [], [], 2)[0] and not got.endswith(b"\033[0n"): got += os.read(0, 200)
termios.tcsetattr(0, termios.TCSANOW, old)
marks = [0x305, 0x30d, 0x30e, 0x310, 0x312, 0x33d, 0x33e, 0x33f, 0x346, 0x34a, 0x34b, 0x34c, 0x350, 0x351, 0x352, 0x357, 0x35b, 0x363, 0x364, 0x365]
w, h = 62, 20
out = "\033[2J\033[H\n \033[1;48;5;%sm > The steps of the checkout look crowded. Take a screenshot and fix them. \033[0m\n\n \033[32m●\033[0m I'll look at the page first.\n\n \033[32m●\033[0m Read \033[1mcheckout.png\033[0m\n" % sys.argv[1]
if b"ghostty" in got:
    d = base64.b64encode(open(os.path.expanduser("~/checkout.png"), "rb").read()).decode()
    for i in range(0, len(d), 4096):
        out += "\033_G%sm=%d;%s\033\\" % ("a=T,U=1,q=2,f=100,i=7,c=%d,r=%d," % (w, h) if i == 0 else "q=2,", i + 4096 < len(d), d[i:i + 4096])
    for r in range(h): out += "   \033[38;5;7m\U0010eeee" + chr(marks[r]) + chr(marks[0]) + "\U0010eeee" * (w - 1) + "\033[0m\n"
out += "\n \033[32m●\033[0m The three steps touch each other. I'll give them more room.\n\n > "
print(out, end="", flush=True); sys.stdin.read()
P
p=$(panes | head -1); "$t" send "%$p" "clear; (exec -a claude python3 ~/agent.py $([ "$theme" = dark ] && echo 238 || echo 254))" --enter; sleep 2.5; at $((W / 2)) $((H - 60)); sleep 0.5; shot agent-picture
k ctrl+comma; w 'pictures from'; sleep 0.5; shot remote-images; k Escape; k Escape
