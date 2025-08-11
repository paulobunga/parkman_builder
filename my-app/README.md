# CheerpX OS Image Creator

This repository contains a script to build custom Linux disk images (`.ext2`) for use with [CheerpX](https://cheerpx.io/). These images are pre-loaded with various development environments.

## Overview

The `create_images.sh` script automates the creation of four distinct disk images for:
- Python
- PHP
- Go
- Node.js

Each image is based on Debian 10 (Buster) for i386 architecture (as required by CheerpX) and comes with PostgreSQL, MySQL, SQLite, Git, and other essential development tools pre-installed.

## Prerequisites

This script is designed to be run on Windows using the Windows Subsystem for Linux (WSL).

### 1. Install WSL

If you do not have WSL installed, please follow the official Microsoft guide:
[Install WSL on Windows](https://learn.microsoft.com/en-us/windows/wsl/install)

We recommend using a modern Linux distribution like **Ubuntu 22.04 LTS**.

### 2. Install Required Tools in WSL

Once your WSL distribution is set up, open its terminal and install the necessary tools for building the images.

For Ubuntu/Debian-based distributions, run the following commands:

```bash
# Update package lists
sudo apt-get update

# Install podman, buildah, and e2fsprogs (for mkfs.ext2)
sudo apt-get install -y podman buildah e2fsprogs
```

## Usage

1.  **Clone this repository or download the script.**
    Open your WSL terminal and clone the repository:
    ```bash
    git clone <repository_url>
    cd <repository_directory>
    ```
    Alternatively, just make sure you have the `create_images.sh` script.

2.  **Make the script executable.**
    In the same directory as the script, run:
    ```bash
    chmod +x create_images.sh
    ```

3.  **Run the script.**
    Execute the script to start the build process:
    ```bash
    ./create_images.sh
    ```
    The script will build each image one by one. This process will take a significant amount of time and will download several hundred megabytes of data.

## Output

The script will create the disk images in a `snapshots` directory within the current folder. You will find the following files:
- `snapshots/snapshot_python.ext2`
- `snapshots/snapshot_php.ext2`
- `snapshots/snapshot_go.ext2`
- `snapshots/snapshot_nodejs.ext2`

These `.ext2` files are now ready to be used with your CheerpX application.

## Troubleshooting

### Build fails with `seccomp` error

If you see an error message during the `buildah build` step that mentions `seccomp` or `Operation not permitted`, your WSL environment may have security restrictions that interfere with the container runtime.

To fix this, you will need to edit the `create_images.sh` script. In each of the `create_*_image` functions, find the `buildah build` line and add the flag `--security-opt seccomp=unconfined`.

**Example:**
Change this line:
```bash
buildah build -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"
```
To this:
```bash
buildah build --security-opt seccomp=unconfined -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"
```

You will need to make this change for all four `buildah build` commands in the script.
