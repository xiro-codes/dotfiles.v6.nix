HOST := `hostname`

# List available commands
default:
    @just --list


# Initialize backups
[group('backups')]
init-backup:
    sudo borg-job-{{HOST}}-local init -e none

# Run borg backup
[group('backups')]
run-backup:
    sudo systemctl start borgbackup-job-{{HOST}}-local.service

# Mount backups
[group('backups')]
mount-backup host=HOST:
    sudo mkdir -p /.recovery
    sudo borg-job-{{HOST}}-local mount /media/Backups/{{host}}/ /.recovery

# Unmount backups
[group('backups')]
umount-backup:
    sudo umount /.recovery


# Check when next backup is scheduled
[group('backups')]
check-timer:
    systemctl list-timers borgbackup-job-{{HOST}}-local.timer

# Show all current backups
[group('backups')]
list-backups:
    sudo borg-job-{{HOST}}-local list


