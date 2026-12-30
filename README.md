# NixOS Image

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-25.11-5277C3?logo=nixos&logoColor=white" alt="NixOS 25.11" />
  <img src="https://img.shields.io/badge/Architecture-x86__64-333333?logo=linux&logoColor=white" alt="x86_64" />
  <img src="https://img.shields.io/badge/Format-QEMU%20QCOW2-6E4C13?logo=qemu&logoColor=white" alt="QEMU QCOW2" />
  <a href="https://github.com/ighynexa/nixos-image/actions/workflows/build.yml"><img src="https://github.com/ighynexa/nixos-image/actions/workflows/build.yml/badge.svg?branch=main" alt="Build workflow" /></a>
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
2. Builds the QEMU image from `configuration.nix`.
3. Uploads the generated image as the `nixos-qcow2` artifact.
4. Starts a QEMU software-emulation boot test and checks for the system login prompt.
5. Uploads the boot log for troubleshooting.

## Build locally

On a machine with Nix installed and the repository cloned:

```bash
nix-build '<nixpkgs/nixos>' -A config.system.build.images.qemu -I nixos-config=./configuration.nix
```

The exact output path is printed by `nix-build`.

## Automated builds

Push a commit to `main`, or manually trigger the workflow from the **Actions** tab.

- [View workflow runs](https://github.com/ighynexa/nixos-image/actions/workflows/build.yml)
- Download the **nixos-qcow2** artifact from a successful run.
- Check the boot-log artifact if the QEMU boot test fails.

## Configuration and security

The system configuration lives in [`configuration.nix`](./configuration.nix).

> **Important:** The current configuration contains a default initial password (`changeme`). It is for development/testing only. Change it before using or sharing an image, and never reuse it for a real system.

## Project status

This project is under active development. A successful image build confirms that the image was generated; the separate QEMU boot test checks whether it reaches the login prompt. Desktop, graphics, and broader hardware compatibility are not currently claimed.

---

<p align="center"><sub>Built with Nix · Tested with QEMU · Automated with GitHub Actions</sub></p>
