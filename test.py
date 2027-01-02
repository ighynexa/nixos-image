import subprocess, time, threading, socket, re, sys
q = subprocess.Popen("qemu-system-x86_64 -M q35 -cpu max -smp 2 -m 3G -accel tcg,thread=multi "
    "-drive file=desktop.qcow2,if=virtio -device virtio-vga -nic user,model=virtio-net-pci "
    "-display none -serial stdio -monitor unix:mon.sock,server,nowait".split(),
    stdin=subprocess.PIPE, stdout=subprocess.PIPE)
log = bytearray(); start = time.time()
def read():
    while b := q.stdout.read1(4096):
        log.extend(b); sys.stdout.write(b.decode(errors="replace")); sys.stdout.flush()
threading.Thread(target=read, daemon=True).start()
def wait(pat, secs):
    end = time.time() + secs
    while time.time() < end and q.poll() is None:
        if re.search(pat, log): return True
        time.sleep(2)
    return False
def send(s): q.stdin.write((s + "\n").encode()); q.stdin.flush(); time.sleep(5)
def shot(name):
    s = socket.socket(socket.AF_UNIX); s.connect("mon.sock"); time.sleep(1)
    s.sendall(f"screendump {name}.ppm\n".encode()); time.sleep(10); s.close()
ok = wait(rb"login: ", 2700)
print(f"\n### RESULT login_prompt={ok} seconds={int(time.time()-start)}", flush=True)
shot("boot")
if ok:
    send("user"); wait(rb"Password", 300); send("changeme")
    print("\n### shell", wait(rb"\$ |\xe2\x9d\xaf", 900), flush=True)
    send("systemctl is-active home-manager-user; journalctl -b --no-pager | grep -iE 'udev.*(timeout|timed out|killing)' | tail; echo DONE$((1+1))")
    wait(rb"DONE2", 1200)
    print(f"\n### total_seconds={int(time.time()-start)}", flush=True)
q.kill(); sys.exit(0 if ok else 1)
