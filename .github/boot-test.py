import glob, os, select, shutil, subprocess, sys, time

shutil.copy(glob.glob("result/*.qcow2")[0], "test.qcow2")
os.chmod("test.qcow2", 0o644)
vm = subprocess.Popen(
    "qemu-system-x86_64 -M q35 -cpu max -smp 2 -m 2G -accel tcg,thread=multi "
    "-drive file=test.qcow2,if=virtio -nic user,model=virtio-net-pci "
    "-display none -monitor none -serial stdio".split(),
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
            sys.stdout.buffer.write(chunk)
            sys.stdout.flush()
            if text in out[start:]:
                return
    vm.kill()
    sys.exit(f"FAIL: did not see {text!r}")

def send(line):
    vm.stdin.write(line.encode() + b"\n")
    vm.stdin.flush()

try:
    expect(b"login: ", 1200); send("root")
    expect(b"Password:", 300); send("changeme")
    expect(b"root@nixos", 300)
    send("ls /etc/nixos/{flake.nix,flake.lock,configuration.nix,hardware-configuration.nix} "
         "&& command -v pw-cli home-manager && ! grep -q ':100[0-9]:' /etc/passwd && echo CHECK'S'_OK; systemctl --failed --no-pager")
    expect(b"CHECKS_OK", 600)
    expect(b"root@nixos", 300)
    print("\nPASS: boot, root login, /etc/nixos, pipewire, no normal user")
finally:
    vm.kill()
