
#!/bin/bash

# Check if exactly one argument is provided
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <filename>"
    exit 1
fi

# Check if the file exists
if [ ! -f "$1" ]; then
    echo "Error: File does not exist."
    exit 1
fi

# Display compression menu using a here document
cat << EOF
Choose a compression method:

1) gzip
2) bzip2
3) compress
4) zip
EOF

# Read user's choice
read -p "Enter your choice: " choice

# Perform compression
case "$choice" in
    1)
        gzip "$1"
        ;;
    2)
        bzip2 "$1"
        ;;
    3)
        compress "$1"
        ;;
    4)
        zip "${1}.zip" "$1"
        ;;
    *)
        echo "Invalid choice."
        exit 1
        ;;
esac

echo "Compression completed."

