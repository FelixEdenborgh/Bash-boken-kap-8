# Exercise 05 – File Information

## Description
This script displays information about a file specified by the user.

Instead of receiving the filename as a command-line argument, the script uses `read` to ask the user for input.

## Features
- Asks the user to enter a filename.
- Checks whether the file exists.
- Displays the file size.
- Displays the file type.
- Displays the inode number.
- Shows which filesystem partition contains the file.
- Displays an error message if the file does not exist.

## Commands used
- `read` – receives input from the user.
- `if` – checks whether the file exists.
- `ls` – displays file information.
- `file` – identifies the file type.
- `df` – displays filesystem information.
- `awk` and `cut` – extract information from command output.

## Usage

```bash
./fileinfo.sh
```

The user is then prompted to enter a filename.
