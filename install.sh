#!/bin/bash
# ============================================================================
#  Sauron's Eye — Installer
#  curl -fsSL https://raw.githubusercontent.com/jorrikklijnsma/saurons-eye/main/install.sh | bash
# ============================================================================

set -euo pipefail

REPO="jorrikklijnsma/saurons-eye"
INSTALL_DIR="/usr/local/bin"
BINARY_NAME="saurons-eye"
DOWNLOAD_URL="https://raw.githubusercontent.com/${REPO}/main/saurons-eye"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo ""
echo -e "${RED}    ╭─────────────╮${NC}"
echo -e "${RED}   ╱  ${YELLOW}◉  ◉  ◉${RED}  ╲${NC}"
echo -e "${RED}  │  ${YELLOW}◉${NC}  ${BOLD}EYE${NC}  ${YELLOW}◉${RED}  │${NC}"
echo -e "${RED}   ╲  ${YELLOW}◉  ◉  ◉${RED}  ╱${NC}"
echo -e "${RED}    ╰─────────────╯${NC}"
echo ""
echo -e "${BOLD}Installing Sauron's Eye...${NC}"
echo ""

# Check for git
if ! command -v git &>/dev/null; then
    echo -e "${RED}Error: git is required but not installed.${NC}"
    exit 1
fi

# Detect OS
OS="$(uname -s)"
case "$OS" in
    Darwin) CLIPBOARD_TOOL="pbcopy (built-in)" ;;
    Linux)
        CLIPBOARD_TOOL="xclip"
        if ! command -v xclip &>/dev/null; then
            echo -e "${YELLOW}Note: xclip not found. Install it for clipboard support:${NC}"
            echo -e "  sudo apt install xclip"
            echo ""
        fi
        ;;
    *)
        echo -e "${YELLOW}Warning: Unsupported OS '${OS}'. Clipboard may not work.${NC}"
        CLIPBOARD_TOOL="unknown"
        ;;
esac

# Download
echo -e "${CYAN}Downloading from ${REPO}...${NC}"
TMPFILE=$(mktemp)
if curl -fsSL "$DOWNLOAD_URL" -o "$TMPFILE"; then
    chmod +x "$TMPFILE"
else
    echo -e "${RED}Error: Failed to download. Check your internet connection.${NC}"
    rm -f "$TMPFILE"
    exit 1
fi

# Install
if [[ -w "$INSTALL_DIR" ]]; then
    mv "$TMPFILE" "${INSTALL_DIR}/${BINARY_NAME}"
else
    echo -e "${YELLOW}Need sudo to install to ${INSTALL_DIR}${NC}"
    sudo mkdir -p "$INSTALL_DIR"
    sudo mv "$TMPFILE" "${INSTALL_DIR}/${BINARY_NAME}"
    sudo chmod +x "${INSTALL_DIR}/${BINARY_NAME}"
fi

# Verify
if command -v "$BINARY_NAME" &>/dev/null; then
    VERSION=$($BINARY_NAME --version)
    echo ""
    echo -e "${GREEN}✓ Successfully installed ${VERSION}${NC}"
    echo -e "  Location:  $(which $BINARY_NAME)"
    echo -e "  Clipboard: ${CLIPBOARD_TOOL}"
    echo ""
    echo -e "${BOLD}Quick start:${NC}"
    echo "  cd your-git-repo"
    echo "  saurons-eye --co      # diffs → clipboard"
    echo "  saurons-eye --help    # see all options"
    echo ""
else
    echo ""
    echo -e "${YELLOW}Installed to ${INSTALL_DIR}/${BINARY_NAME} but it's not in your PATH.${NC}"
    echo ""
    echo "Add this to your ~/.zshrc or ~/.bashrc:"
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    echo ""
    echo "Then restart your terminal or run: source ~/.zshrc"
    echo ""
fi
