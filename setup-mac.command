#!/bin/bash
#
# TDX MCP Server Setup for macOS
# Double-click this file to run the setup wizard
#

# Change to the script's directory
cd "$(dirname "$0")"

clear
echo "=============================================="
echo "  TDX MCP Server Setup for Claude Desktop"
echo "=============================================="
echo ""
echo "This script will:"
echo "  1. Collect your TDX admin API keys"
echo "  2. Install dependencies"
echo "  3. Build the MCP server"
echo "  4. Configure Claude Desktop to use it"
echo ""
echo "You'll need your BEID and Web Services Key from"
echo "TDAdmin > Organization Details > API Settings."
echo ""

# Check for Node.js
if ! command -v node &> /dev/null; then
    echo "ERROR: Node.js is not installed."
    echo "Please install Node.js from https://nodejs.org/ and try again."
    echo ""
    read -p "Press Enter to exit..."
    exit 1
fi

echo "Node.js version: $(node --version)"
echo ""

# Get TDX Base URL
echo "=============================================="
echo "  Step 1: TDX API Configuration"
echo "=============================================="
echo ""
echo "Enter the TDX Web API base URL (no trailing slash)."
echo ""
echo "Default: https://yourorg.teamdynamix.com/TDWebApi/api"
echo ""
read -p "TDX Base URL (press Enter for default): " TDX_BASE_URL

if [ -z "$TDX_BASE_URL" ]; then
    TDX_BASE_URL="https://yourorg.teamdynamix.com/TDWebApi/api"
fi

echo ""
echo "Using Base URL: $TDX_BASE_URL"
echo ""

# Get BEID
read -p "BEID (from TDAdmin): " TDX_BEID
if [ -z "$TDX_BEID" ]; then
    echo "ERROR: BEID is required."
    read -p "Press Enter to exit..."
    exit 1
fi

# Get Web Services Key
echo ""
read -p "Web Services Key (from TDAdmin): " TDX_WEB_SERVICES_KEY
if [ -z "$TDX_WEB_SERVICES_KEY" ]; then
    echo "ERROR: Web Services Key is required."
    read -p "Press Enter to exit..."
    exit 1
fi

# Get TDX App ID
echo ""
read -p "TDX Application ID (integer): " TDX_APP_ID
if [ -z "$TDX_APP_ID" ]; then
    echo "ERROR: App ID is required."
    read -p "Press Enter to exit..."
    exit 1
fi

echo ""
echo "=============================================="
echo "  Step 2: Installing dependencies..."
echo "=============================================="
echo ""

npm install
if [ $? -ne 0 ]; then
    echo ""
    echo "ERROR: npm install failed."
    read -p "Press Enter to exit..."
    exit 1
fi

echo ""
echo "=============================================="
echo "  Step 3: Building MCP server..."
echo "=============================================="
echo ""

npm run build
if [ $? -ne 0 ]; then
    echo ""
    echo "ERROR: Build failed."
    read -p "Press Enter to exit..."
    exit 1
fi

echo ""
echo "=============================================="
echo "  Step 4: Configuring Claude Desktop..."
echo "=============================================="
echo ""

# Get the absolute path to the dist/index.js
MCP_PATH="$(pwd)/dist/index.js"
CONFIG_DIR="$HOME/Library/Application Support/Claude"
CONFIG_FILE="$CONFIG_DIR/claude_desktop_config.json"

# Create config directory if it doesn't exist
mkdir -p "$CONFIG_DIR"

# Use Python to safely update the JSON config
python3 << EOF
import json
import os

config_file = "$CONFIG_FILE"
mcp_path = "$MCP_PATH"
base_url = "$TDX_BASE_URL"
beid = "$TDX_BEID"
web_services_key = "$TDX_WEB_SERVICES_KEY"
app_id = "$TDX_APP_ID"

# Load existing config or create new one
if os.path.exists(config_file):
    with open(config_file, 'r') as f:
        try:
            config = json.load(f)
        except json.JSONDecodeError:
            config = {}
else:
    config = {}

# Ensure mcpServers exists
if 'mcpServers' not in config:
    config['mcpServers'] = {}

# Add/update tdx config
config['mcpServers']['tdx'] = {
    'command': 'node',
    'args': [mcp_path],
    'env': {
        'TDX_BASE_URL': base_url,
        'TDX_BEID': beid,
        'TDX_WEB_SERVICES_KEY': web_services_key,
        'TDX_APP_ID': app_id
    }
}

# Write config back
with open(config_file, 'w') as f:
    json.dump(config, f, indent=2)

print(f"Configuration saved to: {config_file}")
EOF

if [ $? -ne 0 ]; then
    echo ""
    echo "ERROR: Failed to update Claude Desktop configuration."
    read -p "Press Enter to exit..."
    exit 1
fi

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "The TDX MCP server has been configured."
echo ""
echo "Next steps:"
echo "  1. Quit Claude Desktop completely (Cmd+Q)"
echo "  2. Reopen Claude Desktop"
echo "  3. You should see 'tdx' in the MCP tools"
echo ""
echo "You can now use commands like:"
echo "  - 'Search for open tickets assigned to me'"
echo "  - 'Look up person john.doe@example.com'"
echo "  - 'Get ticket #12345'"
echo "  - 'Search the knowledge base for VPN setup'"
echo "  - 'Find all assets in the IT department'"
echo ""
read -p "Press Enter to exit..."
