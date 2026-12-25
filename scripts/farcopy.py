"""Stands for ssh to another machine whose program copies text: started as `exec -a ssh python3 farbox TEXT [SECONDS]`."""
import base64, sys, time
sys.stdout.write("\x1b]52;c;" + base64.b64encode(sys.argv[1].encode().decode("unicode_escape").encode()).decode() + "\x07")
sys.stdout.flush()
time.sleep(float(sys.argv[2]) if len(sys.argv) > 2 else 2)
