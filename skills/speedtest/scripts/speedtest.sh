#!/bin/bash
# Speedtest wrapper script with auto-install and formatted output

# Check and install speedtest if not found
check_and_install() {
    if command -v speedtest &> /dev/null; then
        return 0
    fi

    echo "speedtest not found. Installing..."

    # Try Homebrew first (macOS)
    if command -v brew &> /dev/null; then
        echo "Installing via Homebrew..."
        brew install speedtest-cli
        return $?
    fi

    # Try pip
    if command -v pip3 &> /dev/null; then
        echo "Installing via pip3..."
        pip3 install speedtest-cli
        return $?
    elif command -v pip &> /dev/null; then
        echo "Installing via pip..."
        pip install speedtest-cli
        return $?
    fi

    # Try apt (Debian/Ubuntu)
    if command -v apt-get &> /dev/null; then
        echo "Installing via apt..."
        sudo apt-get update && sudo apt-get install -y speedtest-cli
        return $?
    fi

    echo "Error: Could not install speedtest. Please install manually:"
    echo "  macOS:  brew install speedtest-cli"
    echo "  pip:    pip install speedtest-cli"
    echo "  Ubuntu: sudo apt install speedtest-cli"
    exit 1
}

# Ensure speedtest is available
check_and_install

MODE="${1:-simple}"

case "$MODE" in
    simple)
        speedtest --simple
        ;;
    json)
        speedtest --json
        ;;
    full)
        speedtest
        ;;
    share)
        speedtest --share
        ;;
    download)
        speedtest --no-upload --simple
        ;;
    upload)
        speedtest --no-download --simple
        ;;
    list)
        speedtest --list | head -20
        ;;
    *)
        echo "Usage: speedtest.sh [simple|json|full|share|download|upload|list]"
        exit 1
        ;;
esac
