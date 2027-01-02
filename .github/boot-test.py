import os, re, socket, subprocess, sys, threading, time
desktop = sys.argv[1] == "desktop"
subprocess.run("qemu-img create -q -f qcow2 -F qcow2 -b $(readlink -f result/*.qcow2) test.qcow2 64G", shell=True, check=True)
os.makedirs("shots", exist_ok=True)
vm = subprocess.Popen(
    "qemu-system-aarch64 -M virt -cpu max -smp 4 -m 4G -accel tcg,thread=multi "
    "-bios /usr/share/qemu-efi-aarch64/QEMU_EFI.fd -drive file=test.qcow2,if=virtio "
    "-device virtio-gpu-pci -device qemu-xhci -device usb-kbd -device usb-tablet "
    "-nic user,model=virtio-net-pci -display none -serial stdio "
    "-monitor unix:mon.sock,server,nowait".split(),
    stdin=subprocess.PIPE, stdout=subprocess.PIPE)
out = bytearray()
def read():
    while b := vm.stdout.read1(4096):
        out.extend(b); sys.stdout.write(b.decode(errors="replace")); sys.stdout.flush()
threading.Thread(target=read, daemon=True).start()

def expect(pat, timeout, start=0):
    end = time.time() + timeout
    while time.time() < end and vm.poll() is None:
        if re.search(pat, out[start:]): return
        time.sleep(2)
    sys.exit(f"FAIL: did not see {pat!r}")

def send(line):
    vm.stdin.write(line.encode() + b"\n"); vm.stdin.flush()

def check(cmd, timeout=900):
    n = len(out)
    send(f"{cmd}; echo END$((1+1))"); expect(rb"END2", timeout, n)

def key(k):
    mon.sendall(f"sendkey {k}\n".encode()); time.sleep(0.3); mon.recv(65536)

def typeline(text):
    for c in text:
        key("shift-" + c.lower() if c.isupper() else {" ": "spc", "-": "minus"}.get(c, c))
    key("ret")

def shot(name):
    mon.sendall(f"screendump shots/{name}.ppm\n".encode()); time.sleep(10); mon.recv(65536)

try:
    expect(rb"login: ", 2400)
    time.sleep(30)
    user = "user" if desktop else "root"
    send(user); expect(rb"Password", 300); send("changeme"); time.sleep(30)
    check("uname -m; findmnt -no SOURCE,FSTYPE /boot; df -h /; systemctl --failed --no-pager")
    if desktop:
        check("systemctl is-active home-manager-user; Hyprland --verify-config", 1800)
        mon = socket.socket(socket.AF_UNIX); mon.connect("mon.sock"); mon.recv(65536)
        typeline("user"); time.sleep(10); typeline("changeme"); time.sleep(30); typeline("start-hyprland")
        time.sleep(300); shot("desktop")
        key("meta_l-ret"); time.sleep(120); shot("terminal")
        check("pgrep -a -i hyprland || echo HYPRLAND-NOT-RUNNING; ls ~/.cache/hyprland")
    print("\n### PASS", flush=True)
finally:
    vm.kill()
