# Journal — Blue/Green Release Lab (ID 15)

## Level 1 – Local DNS
Added app.st15.lab and canary.st15.lab to /etc/hosts: 127.0.0.1 on the VM, 192.168.0.215 on Windows.
Problem: bridged adapter got no DHCP address (169.254) and the VM GUI kept freezing.
Fix: worked in the text console, set static IP 192.168.0.215 with nmcli, then connected over SSH from PowerShell.

## Level 2 – Two services
Created system user svc_15 without login shell and two units blue15/green15 (ports 8115/8215) with Restart=on-failure, enabled at boot.
Tested kill -9 on the main PID: systemd restarted the service in about 1 second with a new PID 4336 -> 4377 (seen in journalctl).
Backends run as svc_15, not root, so a hacked app gets minimal rights.

## Level 3 – Switchable Nginx routing
The active color is one line in /etc/nginx/bluegreen15/active.conf (upstream active15), included at http level in the site file.
app.st15.lab -> active15; canary.st15.lab -> always green, but 403 without header X-Release-Track: green.
Every response has X-Student-ID: st15 and X-Upstream ($upstream_addr); "always" adds headers even to the 403 response.
## Level 4 - switch.sh
Script switches to the other color or to blue/green, logs SWITCH/NOOP/FAIL in /var/log/deploy_15.log, exit codes 0/1/2.
ProblemaL: exit code of a for loop is the code of the last command (sleep = 0), so I used a flag variable ok for the health check and tested the FAIL path stopping blue15.
I use "systemctl reload nginx", never restart: reload starts new workers with the new config while old workers finish current reqquests, so no connection is dropped; restart stops nginx completely (errors for users) and if the config were broken nginx would not start again.
## Level 5 - Zero-downtime proof
Ran 300 requests in terminal 1 and switched twice in terminal 2: result non-200: 0.
Problem: first I typed ["$c" = 200 ] without a space after "[" and got "command not found" - "[" is a command and needs spaces.
Safety net: stopped the idle color, switch.sh returned exit 1 and app.st15.lab kept answering from the active color.
## Level 6 - Remote deploy over SSH
User deploy15 has no password and logs in only with my SSH key (ed25519, created on Windows with ssh-keygen); sudoers file made with visudo -f allows only /opt/deploy15/switch.sh as root without password.
"ssh deploy15@192.168.0.215 sudo /opt/deploy15/switch.sh" switches the release from Windows; "sudo cat /etc/shadow" is refused.
switch.sh must not be writable by deploy15: it runs as root, so if deploy15 could edit it, he could add any command and get full root access.

## Level 7 - Version control
Repo ~/bluegreen15-infra with copies of all configs, the script, sudoers line, README and this journal; one commit per level and tag v1.0.
