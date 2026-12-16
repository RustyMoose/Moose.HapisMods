#!/bin/bash

OS=$1
BRANCH=${2:-new-engine}

if [ $# -lt 1 ]; then
  echo "Error: This script requires at least 1 argument."
  echo "Usage: $0 <os> [branch]    (branch defaults to new-engine)"
  exit 1
fi

VALID_OS=("windows" "linux")

APP_ID=258550

# Root
ROOT_DIR=$(dirname "$(realpath "$0")")

# Deps
DEPS_DIR="$ROOT_DIR/dependencies/rust"
TEMP_DEPS_DIR="$DEPS_DIR/.temp"
SHIPPED_DEPS_DIR="$DEPS_DIR/.shipped"

# Tools
TOOLS_DIR="$ROOT_DIR/tools"
DD_DIR="$TOOLS_DIR/DepotDownloader"

# Validate OS input.
if [[ ! " ${VALID_OS[*]} " =~ " ${OS} " ]]; then
    echo "Error: The OS you entered is not valid. Valid options are windows or linux."
    exit 1
fi

# Validate all required directories and files exist.
if [ ! -d "${TOOLS_DIR}" ]; then
    echo "Error: The tools directory could not be found."
    exit 1
fi

if [[ ! -f "$DD_DIR/DepotDownloader" ]]; then
    echo "Error: Could not find the DepotDownloader binary."
    exit 1
fi

echo "Deleting all old deps..."
rm -rf "$DEPS_DIR"/* "$TEMP_DEPS_DIR" "$SHIPPED_DEPS_DIR"

mkdir -p "$TEMP_DEPS_DIR" "$SHIPPED_DEPS_DIR"

# The new engine (Ferrite, .NET 11) ships its managed assemblies flat in bin/. The old Unity
# builds used RustDedicated_Data/Managed/ instead, so a branch still on the old engine downloads
# nothing here. Written here rather than kept in tools/DepotDownloader, which is gitignored.
FILELIST="$TEMP_DEPS_DIR/filelist.txt"
echo 'regex:^bin/[^/]+\.dll$' > "$FILELIST"

echo "Downloading all new deps from branch '$BRANCH'..."
if ! "$DD_DIR/DepotDownloader" -app $APP_ID -os "$OS" -branch "$BRANCH" -filelist "$FILELIST" -dir "$TEMP_DEPS_DIR"; then
    echo "Error: An error occurred while downloading the dependencies."
    rm -rf "$TEMP_DEPS_DIR"
    exit 1
fi

if ! compgen -G "$TEMP_DEPS_DIR/bin/*.dll" > /dev/null; then
    echo "Error: No assemblies were found in bin/. Is '$BRANCH' a new-engine branch?"
    rm -rf "$TEMP_DEPS_DIR"
    exit 1
fi

echo "Moving dependencies from temp directory to shipped directory."
mv "$TEMP_DEPS_DIR"/bin/*.dll "$SHIPPED_DEPS_DIR"

echo "Deleting temp directories and files."
rm -rf "$TEMP_DEPS_DIR"

echo "Dependencies have been successfully updated."
exit 0
