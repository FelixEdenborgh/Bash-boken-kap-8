# Exercise 04 – simple-useradd.sh

## Description
This script automates the creation of a local Linux user account.

It takes a username as an argument and collects additional information from the administrator before creating the account.

## Features
- Checks that exactly one argument (username) is provided.
- Validates the username and checks if it already exists.
- Finds the first available UID and GID.
- Asks the administrator for a user description.
- Displays available login shells and lets the administrator choose one.
- Asks for an account expiration date.
- Allows the administrator to specify additional groups.
- Creates a private group for the user.
- Creates the user and their home directory.
- Sets a default password and forces a password change at the next login.

## Commands used
- `getent` – checks existing users and groups.
- `awk` – searches system files for available UID and GID numbers.
- `groupadd` – creates a private group.
- `useradd` – creates the user account.
- `usermod` – adds the user to additional groups.
- `chpasswd` – sets the user's password.
- `chage` – forces a password change at the next login.

## Usage

```bash
./simple-useradd.sh username
```

**Note:** This script requires root privileges because it modifies system user and group information.
