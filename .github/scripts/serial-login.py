#!/usr/bin/env python3
import argparse
import re
import socket
import sys
import time


def read_until(connection, received, pattern, description, deadline):
    while not pattern.search(received):
        if time.monotonic() >= deadline:
            raise TimeoutError(f"Timed out waiting for {description}")
        connection.settimeout(max(0.1, deadline - time.monotonic()))
        chunk = connection.recv(4096)
        if not chunk:
            raise ConnectionError(f"Serial connection closed waiting for {description}")
        received.extend(chunk)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--log", required=True)
    args = parser.parse_args()

    connection_deadline = time.monotonic() + 30
    received = bytearray()
    connection = None
    try:
        while True:
            try:
                connection = socket.create_connection(("127.0.0.1", args.port), timeout=2)
                break
            except OSError:
                if time.monotonic() >= connection_deadline:
                    raise TimeoutError("QEMU serial port did not become available")
                time.sleep(1)

        deadline = time.monotonic() + 300
        read_until(connection, received, re.compile(rb"nixos login: ?"), "tty login prompt", deadline)
        connection.sendall(b"harshit\n")
        read_until(connection, received, re.compile(rb"Password: ?"), "password prompt", deadline)
        connection.sendall(b"changeme\n")
        shell_prompt = re.compile(rb"[$#][^\r\n]*$")
        read_until(connection, received, shell_prompt, "user shell prompt", deadline)

        connection.sendall(b"stty -echo\n")
        read_until(connection, received, shell_prompt, "quiet shell prompt", deadline)
        connection.sendall(
            b"echo BOOT_LOGIN_OK; id; "
            b"command -v Hyprland; command -v wtype; echo GUEST_CHECKS_DONE\n"
        )
        read_until(connection, received, re.compile(rb"GUEST_CHECKS_DONE"), "guest checks", deadline)
    except (ConnectionError, TimeoutError, OSError) as error:
        with open(args.log, "wb") as log:
            log.write(received)
            log.write(f"\nFAIL: {error}\n".encode())
        raise
    finally:
        if connection is not None:
            connection.close()

    checks = {
        "test user identity": re.search(rb"uid=\d+\(harshit\)", received),
        "Hyprland executable": re.search(rb"/Hyprland\r?\n", received),
        "wtype executable": re.search(rb"/wtype\r?\n", received),
    }
    with open(args.log, "wb") as log:
        log.write(received)
        log.write(b"\n")
        for label, passed in checks.items():
            log.write(f"{'PASS' if passed else 'FAIL'}: {label}\n".encode())
    for label, passed in checks.items():
        print(f"{'PASS' if passed else 'FAIL'}: {label}")
    if not all(checks.values()):
        return 1
    print("PASS: tty login and desktop executable checks")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ConnectionError, TimeoutError, OSError) as error:
        print(f"FAIL: {error}", file=sys.stderr)
        sys.exit(1)
