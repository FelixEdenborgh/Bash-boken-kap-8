
#!/bin/bash

# Check that no arguments are provided
if [ "$#" -ne 0 ]; then
    echo "Usage: $0"
    exit 1
fi

# Define backup paths
BACKUP_DIR="/var/backups"
HOME_DIR="$HOME"
DATE=$(date +%Y%m%d_%H%M%S)
FULL_BACKUP="$BACKUP_DIR/full-backup.tar.gz"
BACKUP_FILE=""

# Create backup directory if it does not exist
mkdir -p "$BACKUP_DIR"

# Check available disk space
HOME_SIZE=$(du -sk "$HOME_DIR" | cut -f1)
FREE_SPACE=$(df -k "$BACKUP_DIR" | awk 'NR==2 {print $4}')

if [ "$FREE_SPACE" -lt "$HOME_SIZE" ]; then
    echo "Error: Not enough free disk space for backup."
    exit 1
fi

# Ask user for backup type
echo "Choose backup type:"
echo "1) Full backup"
echo "2) Incremental backup"
read -p "Enter your choice: " choice

# Check if a full backup exists
if [ ! -f "$FULL_BACKUP" ]; then
    echo "No full backup found. A full backup will be created."
    choice=1
fi

# Handle backup type
case "$choice" in
    1)
        echo "Creating full backup..."

        tar -cvpzf "$BACKUP_DIR/full-backup-$DATE.tar.gz" "$HOME_DIR"

        BACKUP_FILE="$BACKUP_DIR/full-backup-$DATE.tar.gz"
        cp "$BACKUP_FILE" "$FULL_BACKUP"
        ;;

    2)
        FULL_AGE=$(( ($(date +%s) - $(stat -c %Y "$FULL_BACKUP")) / 86400 ))

        if [ "$FULL_AGE" -gt 7 ]; then
            echo "Full backup is older than one week. Creating a new full backup."
            tar -cvpzf "$BACKUP_DIR/full-backup-$DATE.tar.gz" "$HOME_DIR"
            BACKUP_FILE="$BACKUP_DIR/full-backup-$DATE.tar.gz"
            cp "$BACKUP_FILE" "$FULL_BACKUP"
        else
            echo "Creating incremental backup..."
            tar --listed-incremental="$BACKUP_DIR/backup.snar" \
                -cvpzf "$BACKUP_DIR/incremental-backup-$DATE.tar.gz" "$HOME_DIR"

            BACKUP_FILE="$BACKUP_DIR/incremental-backup-$DATE.tar.gz"
        fi
        ;;

    *)
        echo "Invalid choice."
        exit 1
        ;;
esac

# Check that backup was created
if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup failed."
    exit 1
fi

# Display backup size
echo "Backup completed successfully."
echo "Compressed backup size:"
du -h "$BACKUP_FILE"

