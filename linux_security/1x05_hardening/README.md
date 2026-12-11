# Linux Capstone: Hardening Automation

Modular Bash automation tool designed to harden Ubuntu 22.04
servers according to the DataFortress STIG-2024 policy.

## Architecture

- harden.sh: Main entry point.
- config/harden.cfg: Configuration variables.
- lib/network.sh: Network hardening.
- lib/ssh.sh: SSH hardening.
- lib/identity.sh: Identity and password management.
- lib/system.sh: System hardening.

## Usage

Run with root privileges: sudo ./harden.sh

## Logging

All hardening actions are logged in /var/log/hardening.log.