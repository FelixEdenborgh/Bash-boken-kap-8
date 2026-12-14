
#!/bin/bash

# Check number of arguments
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <username>"
    exit 1
fi

USERNAME="$1"

# Validate username
if [[ ! "$USERNAME" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
    echo "Error: Invalid username."
    exit 1
fi

# Check if user already exists
if getent passwd "$USERNAME" > /dev/null; then
    echo "Error: User already exists."
    exit 1
fi

# Find first free UID
UID_MIN=$(awk '$1 == "UID_MIN" {print $2}' /etc/login.defs)
[ -z "$UID_MIN" ] && UID_MIN=1000

UID_NUMBER=$UID_MIN

while awk -F: -v id="$UID_NUMBER" '$3 == id {found=1} END {exit !found}' /etc/passwd
do
    ((UID_NUMBER++))
done

echo "Available UID: $UID_NUMBER"

# Find first free GID
GID_MIN=$(awk '$1 == "GID_MIN" {print $2}' /etc/login.defs)
[ -z "$GID_MIN" ] && GID_MIN=1000

GID_NUMBER=$GID_MIN

while awk -F: -v id="$GID_NUMBER" '$3 == id {found=1} END {exit !found}' /etc/group
do
    ((GID_NUMBER++))
done

echo "Available GID: $GID_NUMBER"

# Ask for user information
read -r -p "Enter user description: " COMMENT

# Display available shells
echo "Available shells:"
SHELLS=()

while IFS= read -r SHELL_OPTION
do
    if [ -x "$SHELL_OPTION" ]; then
        SHELLS+=("$SHELL_OPTION")
    fi
done < /etc/shells

for i in "${!SHELLS[@]}"
do
    echo "$((i + 1))) ${SHELLS[$i]}"
done

read -r -p "Choose shell number: " SHELL_CHOICE

if ! [[ "$SHELL_CHOICE" =~ ^[0-9]+$ ]] ||
   [ "$SHELL_CHOICE" -lt 1 ] ||
   [ "$SHELL_CHOICE" -gt "${#SHELLS[@]}" ]; then
    echo "Error: Invalid shell choice."
    exit 1
fi

USER_SHELL="${SHELLS[$((SHELL_CHOICE - 1))]}"

# Ask for expiration date
read -r -p "Enter expiration date (YYYY-MM-DD): " EXPIRY

if ! [[ "$EXPIRY" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] ||
   ! date -d "$EXPIRY" > /dev/null 2>&1; then
    echo "Error: Invalid expiration date."
    exit 1
fi

# Ask for additional groups
read -r -p "Enter additional groups (comma separated), or leave empty: " EXTRA_GROUPS

if [ -n "$EXTRA_GROUPS" ]; then
    IFS=',' read -r -a GROUP_ARRAY <<< "$EXTRA_GROUPS"

    for GROUP in "${GROUP_ARRAY[@]}"
    do
        if ! getent group "$GROUP" > /dev/null; then
            echo "Error: Group $GROUP does not exist."
            exit 1
        fi
    done
fi

# Create private group
groupadd -g "$GID_NUMBER" "$USERNAME" || exit 1

# Create user and home directory
useradd -u "$UID_NUMBER" \
        -g "$USERNAME" \
        -c "$COMMENT" \
        -s "$USER_SHELL" \
        -e "$EXPIRY" \
        -m -d "/home/$USERNAME" \
        "$USERNAME" || exit 1

# Add user to additional groups
if [ -n "$EXTRA_GROUPS" ]; then
    usermod -aG "$EXTRA_GROUPS" "$USERNAME" || exit 1
fi

# Set default password
DEFAULT_PASSWORD="ChangeMe123!"
echo "$USERNAME:$DEFAULT_PASSWORD" | chpasswd

# Force password change at next login
chage -d 0 "$USERNAME"

echo "User created successfully!"
echo "Username: $USERNAME"
echo "UID: $UID_NUMBER"
echo "GID: $GID_NUMBER"
echo "Home directory: /home/$USERNAME"
echo "Shell: $USER_SHELL"
echo "Temporary password: $DEFAULT_PASSWORD"
echo "The user must change the password at next login."

