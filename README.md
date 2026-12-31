# NixOS Image

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-25.11-5277C3?logo=nixos&logoColor=white" alt="NixOS 25.11" />
  <img src="https://img.shields.io/badge/Architecture-x86__64-333333?logo=linux&logoColor=white" alt="x86_64" />
  <img src="https://img.shields.io/badge/Format-QEMU%20QCOW2-6E4C13?logo=qemu&logoColor=white" alt="QEMU QCOW2" />
</p>

<p align="center"><strong>A reproducible NixOS 25.11 QEMU image, built and boot-tested with GitHub Actions.</strong></p>

---

## `fastfetch` · project profile

```text
          ▗▄▄▄       ▗▄▄▄▄    NixOS Image
          ▜███▙       ▜███▙   ─────────────────────────
           ▜███▙       ▜███▙  OS        NixOS 25.11
    ▟█████████████████▙ ▜███▙ Platform  QEMU
   ▟███████████████████▙ ▜███▙ Arch      x86_64
   ▜███████████████████▛ ▟███▛ Format    QCOW2
    ▜█████████████████▛ ▟███▛  Build     Nix + GitHub Actions
      ▜█████████████▛ ▟███▛    Test      QEMU software boot
        ▜█████████▛ ▟███▛      Branch    main
          ▜█████▛ ▟███▛
            ▜██▛ ▟██▛
```

## What is this?

This repository builds a bootable **NixOS 25.11 virtual-machine image** for QEMU in QCOW2 format.

The build is automated through GitHub Actions. The workflow:

1. Checks out the repository and installs Nix.
2. Builds the QEMU image from the flake and `configuration.nix`.
3. Uploads the generated image as the `nixos-qcow2` artifact.
4. Tries a KVM boot when `/dev/kvm` is available, then boots with TCG.
5. Logs in on the serial tty as `harshit` and checks the user identity and desktop test tools.
6. Uploads per-accelerator serial/QEMU logs.

The CI tests prove that the guest boots and accepts a tty login; they do not launch a graphical Hyprland session or exercise desktop keybindings.

## Build locally

On a machine with Nix flakes enabled and the repository cloned:

```bash
nix build --print-build-logs .#nixosConfigurations.qemu.config.system.build.images.qemu
```

The image output is available through the `result` symlink.

## Automated builds

Push a commit to `main`, or manually trigger the workflow from the **Actions** tab.

- [View workflow runs](https://github.com/ighynexa/nixos-image/actions/workflows/build.yml)
- Download the **nixos-qcow2** artifact from a successful run.
- Check the boot-log artifact if the QEMU boot test fails.

## Configuration and security

The system configuration lives in [`configuration.nix`](./configuration.nix).
The `flake.nix` pins Nixpkgs and Home Manager to their NixOS 25.11 release branches; user desktop settings are in [`home/harshit.nix`](./home/harshit.nix).

## Desktop

Log in on the tty as `harshit`, then run `Hyprland`. The default Hyprland bindings are:

| Binding | Action |
| --- | --- |
| `Super+Enter` | Open Kitty |
| `Super+Space` | Open the Rofi app launcher |
| `Super+E` | Open Thunar |
| `Super+N` | Open Neovim with LazyVim |
| `Super+B` | Open LibreWolf |
| `Super+X` | Open PulseAudio Volume Control |
| `Super+Q` | Close the focused window |
| `Super+V` | Toggle floating |
| `Super+F` | Toggle fullscreen |
| `Super+1/2/3` | Switch workspace |
| `Super+Shift+1/2/3` | Move window to workspace |
| `Super+Shift+M` | Exit Hyprland |

OpenSSH is enabled with password authentication disabled; add an authorized key before connecting. VNC clients/servers are installed, and WayVNC is configured to bind to loopback, but no VNC server is automatically started. Spotify creates its own preferences on first launch.

Nixpkgs currently marks its LibreWolf binary wrapper and unwrapped package insecure because they lack an active package maintainer. The configuration uses the official `162.0.1-1` binary with a fixed hash and permits only those exact package versions; review both when updating the binary.

> **Important:** The current configuration contains a default initial password (`changeme`). It is for development/testing only. Change it before using or sharing an image, and never reuse it for a real system.

## Project status

This project is under active development. The CI boot/login checks do not certify graphical, audio, VNC, or application functionality; those require an interactive desktop session.

---

<p align="center"><sub>Built with Nix flakes · Boot-tested with QEMU · Automated with GitHub Actions</sub></p>
