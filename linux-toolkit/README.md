# Linux Administration & Automation Toolkit

Run `bash linux-toolkit/bin/health-report.sh` for a read-only host report. `bash linux-toolkit/bin/check-disk.sh 85` exits 1 if a filesystem reaches the threshold. `bash linux-toolkit/bin/backup.sh /path/to/source /path/to/backups` creates a permission-restricted gzip archive and SHA-256 checksum. `bash linux-toolkit/bin/restore-check.sh /path/to/archive.tar.gz` verifies checksum and lists files without extracting. Use only trusted archives; checksum alone is not an authenticity guarantee. Test restores into a new empty directory, never overwrite live files. Backups are not encrypted or automatically retained.

Optional install on a disposable Debian/Ubuntu VM with systemd and Ansible:

```bash
ansible-playbook -i linux-toolkit/ansible/inventory.ini linux-toolkit/ansible/site.yml --ask-become-pass
systemctl list-timers lab-health.timer
sudo systemctl start lab-health.service
journalctl -u lab-health.service --no-pager
```

This changes the host by installing packages, copying scripts and enabling a timer. No SSH, firewall, user account or kernel settings are changed. Remove installed files when done:

```bash
sudo systemctl disable --now lab-health.timer
sudo rm /etc/systemd/system/lab-health.{timer,service}
sudo rm -r /usr/local/lib/engineering-lab
sudo systemctl daemon-reload
```
