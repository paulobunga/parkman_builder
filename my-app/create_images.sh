#!/bin/bash
set -e

# This script builds multiple .ext2 disk images for use with CheerpX.
# It is intended to be run in a WSL environment on Windows.

# --- Configuration ---
IMAGE_SIZE="2G" # Size of the disk images, 1G might be too small for all tools.

# --- Helper Functions ---
info() {
    echo "[INFO] $1"
}

error() {
    echo "[ERROR] $1" >&2
    exit 1
}

check_commands() {
    info "Checking for required commands..."
    for cmd in buildah podman mkfs.ext2; do
        if ! command -v $cmd &> /dev/null; then
            error "$cmd could not be found. Please install it."
        fi
    done
    info "All required commands are present."
}

# --- Image Creation Functions ---

create_python_image() {
    info "--- Creating Python image ---"
    local image_name="python"
    local dockerfile_path="Dockerfile.${image_name}"
    local container_name="cheerpx_container_${image_name}"
    local fs_dir="cheerpx_fs_${image_name}"
    local output_image="snapshots/snapshot_${image_name}.ext2"

    # Create Dockerfile
    info "Generating Dockerfile for Python..."
    cat > "${dockerfile_path}" <<EOF
FROM --platform=i386 docker.io/i386/debian:buster

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \\
    build-essential \\
    git \\
    curl \\
    wget \\
    sqlite3 \\
    postgresql \\
    default-mysql-server \\
    python3 \\
    python3-pip \\
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m user && echo "user:password" | chpasswd
RUN echo 'root:password' | chpasswd
CMD [ "/bin/bash" ]
EOF

    # Build image using buildah
    info "Building container image with buildah..."
    buildah build -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"

    # Create container using podman
    info "Creating container with podman..."
    podman create --name "${container_name}" "${image_name}_image"

    # Copy filesystem from container
    info "Copying filesystem from container..."
    rm -rf "${fs_dir}" # Clean up previous runs
    mkdir -p "${fs_dir}"
    podman unshare podman cp "${container_name}":/ "${fs_dir}/"

    # Create ext2 filesystem
    info "Creating ext2 filesystem at ${output_image}..."
    rm -f "${output_image}" # Clean up previous runs
    podman unshare mkfs.ext2 -b 4096 -d "${fs_dir}/" "${output_image}" "${IMAGE_SIZE}"

    # Cleanup
    info "Cleaning up temporary files..."
    podman rm "${container_name}"
    rm -rf "${fs_dir}"
    rm "${dockerfile_path}"

    info "Python image created successfully!"
}


create_php_image() {
    info "--- Creating PHP image ---"
    local image_name="php"
    local dockerfile_path="Dockerfile.${image_name}"
    local container_name="cheerpx_container_${image_name}"
    local fs_dir="cheerpx_fs_${image_name}"
    local output_image="snapshots/snapshot_${image_name}.ext2"

    # Create Dockerfile
    info "Generating Dockerfile for PHP..."
    cat > "${dockerfile_path}" <<EOF
FROM --platform=i386 docker.io/i386/debian:buster

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \\
    build-essential \\
    git \\
    curl \\
    wget \\
    unzip \\
    sqlite3 \\
    postgresql \\
    default-mysql-server \\
    php \\
    php-cli \\
    php-mysql \\
    php-pgsql \\
    php-sqlite3 \\
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m user && echo "user:password" | chpasswd
RUN echo 'root:password' | chpasswd
CMD [ "/bin/bash" ]
EOF

    # Build image using buildah
    info "Building container image with buildah..."
    buildah build -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"

    # Create container using podman
    info "Creating container with podman..."
    podman create --name "${container_name}" "${image_name}_image"

    # Copy filesystem from container
    info "Copying filesystem from container..."
    rm -rf "${fs_dir}"
    mkdir -p "${fs_dir}"
    podman unshare podman cp "${container_name}":/ "${fs_dir}/"

    # Create ext2 filesystem
    info "Creating ext2 filesystem at ${output_image}..."
    rm -f "${output_image}"
    podman unshare mkfs.ext2 -b 4096 -d "${fs_dir}/" "${output_image}" "${IMAGE_SIZE}"

    # Cleanup
    info "Cleaning up temporary files..."
    podman rm "${container_name}"
    rm -rf "${fs_dir}"
    rm "${dockerfile_path}"

    info "PHP image created successfully!"
}

create_go_image() {
    info "--- Creating Go image ---"
    local image_name="go"
    local dockerfile_path="Dockerfile.${image_name}"
    local container_name="cheerpx_container_${image_name}"
    local fs_dir="cheerpx_fs_${image_name}"
    local output_image="snapshots/snapshot_${image_name}.ext2"

    # Create Dockerfile
    info "Generating Dockerfile for Go..."
    cat > "${dockerfile_path}" <<EOF
FROM --platform=i386 docker.io/i386/debian:buster

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \\
    build-essential \\
    git \\
    curl \\
    wget \\
    unzip \\
    sqlite3 \\
    postgresql \\
    default-mysql-server \\
    golang \\
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m user && echo "user:password" | chpasswd
RUN echo 'root:password' | chpasswd
CMD [ "/bin/bash" ]
EOF

    # Build image using buildah
    info "Building container image with buildah..."
    buildah build -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"

    # Create container using podman
    info "Creating container with podman..."
    podman create --name "${container_name}" "${image_name}_image"

    # Copy filesystem from container
    info "Copying filesystem from container..."
    rm -rf "${fs_dir}"
    mkdir -p "${fs_dir}"
    podman unshare podman cp "${container_name}":/ "${fs_dir}/"

    # Create ext2 filesystem
    info "Creating ext2 filesystem at ${output_image}..."
    rm -f "${output_image}"
    podman unshare mkfs.ext2 -b 4096 -d "${fs_dir}/" "${output_image}" "${IMAGE_SIZE}"

    # Cleanup
    info "Cleaning up temporary files..."
    podman rm "${container_name}"
    rm -rf "${fs_dir}"
    rm "${dockerfile_path}"

    info "Go image created successfully!"
}

create_nodejs_image() {
    info "--- Creating Node.js image ---"
    local image_name="nodejs"
    local dockerfile_path="Dockerfile.${image_name}"
    local container_name="cheerpx_container_${image_name}"
    local fs_dir="cheerpx_fs_${image_name}"
    local output_image="snapshots/snapshot_${image_name}.ext2"

    # Create Dockerfile
    info "Generating Dockerfile for Node.js..."
    cat > "${dockerfile_path}" <<EOF
FROM --platform=i386 docker.io/i386/debian:buster

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \\
    build-essential \\
    git \\
    curl \\
    wget \\
    unzip \\
    sqlite3 \\
    postgresql \\
    default-mysql-server \\
    nodejs \\
    npm \\
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m user && echo "user:password" | chpasswd
RUN echo 'root:password' | chpasswd
CMD [ "/bin/bash" ]
EOF

    # Build image using buildah
    info "Building container image with buildah..."
    buildah build -f "${dockerfile_path}" --dns=none --platform linux/i386 -t "${image_name}_image"

    # Create container using podman
    info "Creating container with podman..."
    podman create --name "${container_name}" "${image_name}_image"

    # Copy filesystem from container
    info "Copying filesystem from container..."
    rm -rf "${fs_dir}"
    mkdir -p "${fs_dir}"
    podman unshare podman cp "${container_name}":/ "${fs_dir}/"

    # Create ext2 filesystem
    info "Creating ext2 filesystem at ${output_image}..."
    rm -f "${output_image}"
    podman unshare mkfs.ext2 -b 4096 -d "${fs_dir}/" "${output_image}" "${IMAGE_SIZE}"

    # Cleanup
    info "Cleaning up temporary files..."
    podman rm "${container_name}"
    rm -rf "${fs_dir}"
    rm "${dockerfile_path}"

    info "Node.js image created successfully!"
}


# --- Main Execution ---
main() {
    info "Starting image creation process..."
    check_commands
    mkdir -p snapshots

    create_python_image
    create_php_image
    create_go_image
    create_nodejs_image

    info "All images created successfully!"
}

main "$@"
