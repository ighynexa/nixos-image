import glob, os, re, select, shutil, socket, subprocess, sys, time

shutil.copy(glob.glob("result/*.qcow2")[0], "test.qcow2")
os.chmod("test.qcow2", 0o644)
os.makedirs("shots", exist_ok=True)
accel = ["-accel", "kvm"] if os.access("/dev/kvm", os.W_OK) else ["-accel", "tcg,thread=multi"]
vm = subprocess.Popen(
    ["qemu-system-x86_64", "-M", "q35", "-cpu", "max", "-smp", "4", "-m", "4G", *accel,
     "-drive", "file=test.qcow2,if=virtio", "-nic", "user,model=virtio-net-pci",
     "-device", "virtio-vga", "-display", "none", "-serial", "stdio",
     "-monitor", "unix:mon.sock,server,nowait"],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE)
out = b""

def expect(text, timeout):
    global out
    end, start = time.time() + timeout, len(out)
    while time.time() < end:
        if select.select([vm.stdout], [], [], 1)[0]:
            chunk = os.read(vm.stdout.fileno(), 4096)
            if not chunk:
                break
            out += chunk
            if text in out[start:]:
                return
    print(out[-4000:].decode(errors="replace"))
    vm.kill()
    sys.exit(f"FAIL: did not see {text!r}")

def send(line):
    vm.stdin.write(line.encode() + b"\n")
    vm.stdin.flush()

mon = None
def key(k):
    mon.sendall(f"sendkey {k}\n".encode())
    time.sleep(0.2)
    mon.recv(65536)

def typeline(text):
    for c in text:
        key("shift-" + c.lower() if c.isupper() else {" ": "spc"}.get(c, c))
    key("ret")

def shot(name):
    mon.sendall(f"screendump shots/{name}.ppm\n".encode())
    time.sleep(3)
    mon.recv(65536)

try:
    expect(b"login: ", 1200)
    time.sleep(30)
    send("user"); expect(b"Password:", 300); send("changeme")
    time.sleep(20)
    send("echo CHECK'S'_BEGIN; systemctl is-active home-manager-user; "
         "Hyprland --verify-config; echo CHECK'S'_END")
    expect(b"CHECKS_END", 900)
    log = out.split(b"CHECKS_BEGIN")[-1].decode(errors="replace")
    print(re.sub(r"\x1b\[[0-9;?]*[a-zA-Z]", "", log)[-5000:])
    mon = socket.socket(socket.AF_UNIX); mon.connect("mon.sock"); mon.recv(65536)
    typeline("user"); time.sleep(8); typeline("changeme"); time.sleep(20); typeline("Hyprland")
    time.sleep(90); shot("desktop")
    key("meta_l-ret"); time.sleep(45); shot("terminal")
    print("SCREENSHOTS_TAKEN")
finally:
    vm.kill()
