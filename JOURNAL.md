# Journal — Blue/Green Release Lab (ID 15)

## Level 1 – Local DNS
Added app.st15.lab and canary.st15.lab to /etc/hosts: 127.0.0.1 on the VM, 192.168.0.215 on Windows.
Problem: bridged adapter got no DHCP address (169.254) and the VM GUI kept freezing.
Fix: worked in the text console, set static IP 192.168.0.215 with nmcli, then connected over SSH from PowerShell.
