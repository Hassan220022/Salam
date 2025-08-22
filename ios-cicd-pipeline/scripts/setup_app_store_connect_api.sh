#!/bin/bash

# Script to help set up App Store Connect API Key
# This script guides you through the process of creating and configuring an API key

set -e

echo "=========================================="
echo "App Store Connect API Key Setup Helper"
echo "=========================================="
echo ""
echo "This script will guide you through setting up an App Store Connect API key for CI/CD."
echo ""
echo "Prerequisites:"
echo "1. You must have an Apple Developer account with Admin or Account Holder role"
echo "2. Access to App Store Connect (https://appstoreconnect.apple.com)"
echo ""
echo "Press Enter to continue or Ctrl+C to exit..."
read

echo ""
echo "Step 1: Create an API Key in App Store Connect"
echo "----------------------------------------------"
echo "1. Go to https://appstoreconnect.apple.com/access/api"
echo "2. Click the '+' button to create a new API key"
echo "3. Enter a name (e.g., 'CI/CD Pipeline Key')"
echo "4. Select 'Admin' access (or appropriate role)"
echo "5. Click 'Generate'"
echo ""
echo "Press Enter after you've created the key..."
read

echo ""
echo "Step 2: Download and Save the API Key"
echo "-------------------------------------"
echo "1. Download the .p8 file (you can only download it once!)"
echo "2. Note down the following information:"
echo "   - Key ID (shown in the table)"
echo "   - Issuer ID (shown at the top of the API Keys page)"
echo "   - Team ID (visible in your Apple Developer account)"
echo ""
echo "Press Enter when you have this information..."
read

echo ""
echo "Step 3: Enter Your API Key Information"
echo "--------------------------------------"
read -p "Enter your Key ID: " KEY_ID
read -p "Enter your Issuer ID: " ISSUER_ID
read -p "Enter your Team ID: " TEAM_ID
read -p "Enter the path to your .p8 file: " P8_FILE_PATH

# Verify the .p8 file exists
if [ ! -f "$P8_FILE_PATH" ]; then
    echo "Error: .p8 file not found at $P8_FILE_PATH"
    exit 1
fi

echo ""
echo "Step 4: Converting API Key for CI/CD Use"
echo "----------------------------------------"

# Read and base64 encode the .p8 file content
P8_CONTENT=$(cat "$P8_FILE_PATH" | base64 | tr -d '\n')

# Create environment variables file
cat > .env.example << EOF
# App Store Connect API Configuration
APP_STORE_CONNECT_API_KEY_ID=$KEY_ID
APP_STORE_CONNECT_ISSUER_ID=$ISSUER_ID
APP_STORE_CONNECT_API_KEY_CONTENT=$P8_CONTENT

# Apple Developer Account
TEAM_ID=$TEAM_ID
APPLE_ID=your_apple_id@example.com
ITC_TEAM_ID=$TEAM_ID

# App Configuration
APP_IDENTIFIER=com.yourcompany.yourapp
APP_APPLE_ID=YOUR_APP_ID_FROM_APP_STORE_CONNECT

# Match Configuration (for code signing)
MATCH_GIT_URL=https://github.com/yourusername/certificates
MATCH_GIT_BRANCH=master
MATCH_PASSWORD=your_match_password

# Optional: Slack webhook for notifications
SLACK_URL=https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK
EOF

echo ""
echo "✅ API Key configuration has been saved to .env.example"
echo ""
echo "Step 5: GitHub Actions Secrets Setup"
echo "------------------------------------"
echo "Add these secrets to your GitHub repository:"
echo "(Go to Settings > Secrets and variables > Actions)"
echo ""
echo "1. APP_STORE_CONNECT_API_KEY_ID: $KEY_ID"
echo "2. APP_STORE_CONNECT_ISSUER_ID: $ISSUER_ID"
echo "3. APP_STORE_CONNECT_API_KEY_CONTENT: <base64 encoded content saved in .env.example>"
echo "4. TEAM_ID: $TEAM_ID"
echo ""
echo "Additional secrets needed:"
echo "5. MATCH_PASSWORD: <your match repository password>"
echo "6. MATCH_GIT_BASIC_AUTHORIZATION: <base64 encoded 'username:personal_access_token'>"
echo ""
echo "To create MATCH_GIT_BASIC_AUTHORIZATION:"
echo "echo -n 'your_github_username:your_personal_access_token' | base64"
echo ""
echo "⚠️  IMPORTANT: Keep your .p8 file and these credentials secure!"
echo "Never commit them to your repository!"
echo ""
echo "Setup complete! You can now use these credentials in your CI/CD pipeline."