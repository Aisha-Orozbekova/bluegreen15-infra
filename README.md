# Blue/Green Release Lab - ID 15 (Aisha Orozbekova, SCA-25C)
Zero-downtime blue/green deployment with systemd, Nginx and a Bash switch script.
## Files
- app.py - backend (/opt/app15/app.py)
- blue15.service, green15.service - systemd units (ports 8115 / 8215)
- nginx-site.conf, active.conf - Nginx config (/etc/nginx/sites-available/bluegreen15, /etc/nginx/bluegreen15/active.conf)
- switch.sh - switch script (/opt/deploy15/switch.sh)
- sudoers-deploy15 - sudoers rule for the deploy user
- JOURNAL.md - work journal

## Usage
sudo /opt/deploy15/switch.sh      # switch to other color
sudo /opt/deploy15/switch.sh blue   # switch to blue
sudo /opt/deploy15/switch.sh green  # switch to green
