# Journal — Blue/Green Release Lab (ID 15)

## Level 1 – Local DNS
Added app.st15.lab and canary.st15.lab to /etc/hosts: 127.0.0.1 on the VM, 192.168.0.215 on Windows.
Problem: bridged adapter got no DHCP address (169.254) and the VM GUI kept freezing.
Fix: worked in the text console, set static IP 192.168.0.215 with nmcli, then connected over SSH from PowerShell.

## Level 2 – Two services
Created system user svc_15 without login shell and two units blue15/green15 (ports 8115/8215) with Restart=on-failure, enabled at boot.
Tested kill -9 on the main PID: systemd restarted the service in about 1 second with a new PID 4336 -> 4377 (seen in journalctl).
Backends run as svc_15, not root, so a hacked app gets minimal rights.
