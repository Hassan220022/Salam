#!/bin/bash

# Script to help set up Fastlane Match for code signing
# This script guides you through the process of setting up Match

set -e

echo "=========================================="
echo "Fastlane Match Setup Helper"
echo "=========================================="
echo ""
echo "This script will help you set up Fastlane Match for managing iOS certificates and provisioning profiles."
echo ""
echo "Prerequisites:"
echo "1. A private Git repository to store certificates (create one if you haven't)"
echo "2. Access to your Apple Developer account"
echo "3. Fastlane installed (we'll check this)"
echo ""
echo "Press Enter to continue or Ctrl+C to exit..."
read

# Check if Fastlane is installed
if ! command -v fastlane &> /dev/null; then
    echo "Fastlane is not installed. Installing now..."
    sudo gem install fastlane
fi

echo ""
echo "Step 1: Create a Private Git Repository"
echo "---------------------------------------"
echo "If you haven't already, create a PRIVATE repository on GitHub/GitLab/Bitbucket"
echo "to store your certificates and provisioning profiles."
echo ""
echo "Suggested repository name: 'ios-certificates' or 'certificates'"
echo ""
echo "⚠️  IMPORTANT: This repository MUST be private!"
echo ""
read -p "Enter your certificates repository URL (e.g., https://github.com/username/certificates): " MATCH_REPO

echo ""
echo "Step 2: Generate a Personal Access Token"
echo "----------------------------------------"
echo "For GitHub:"
echo "1. Go to https://github.com/settings/tokens"
echo "2. Click 'Generate new token' > 'Generate new token (classic)'"
echo "3. Give it a name (e.g., 'Match CI/CD')"
echo "4. Select scopes: 'repo' (all sub-permissions)"
echo "5. Click 'Generate token' and copy it"
echo ""
echo "For other providers, generate a token with repository read/write access."
echo ""
read -p "Enter your Git username: " GIT_USERNAME
read -s -p "Enter your personal access token: " GIT_TOKEN
echo ""

echo ""
echo "Step 3: Match Configuration"
echo "---------------------------"
read -p "Enter your app bundle identifier (e.g., com.company.app): " BUNDLE_ID
read -p "Enter your Apple ID email: " APPLE_ID
read -p "Enter your Apple Developer Team ID: " TEAM_ID

echo ""
echo "Step 4: Create Match Password"
echo "-----------------------------"
echo "Match encrypts your certificates with a password."
echo "Choose a strong password and save it securely."
echo ""
read -s -p "Enter a password for Match encryption: " MATCH_PASSWORD
echo ""
read -s -p "Confirm password: " MATCH_PASSWORD_CONFIRM
echo ""

if [ "$MATCH_PASSWORD" != "$MATCH_PASSWORD_CONFIRM" ]; then
    echo "Passwords don't match. Exiting."
    exit 1
fi

echo ""
echo "Step 5: Initialize Match"
echo "------------------------"
echo "Creating Match configuration..."

# Create a temporary Matchfile
cat > Matchfile.temp << EOF
git_url("$MATCH_REPO")
git_branch("master")
storage_mode("git")
type("development")
app_identifier(["$BUNDLE_ID"])
username("$APPLE_ID")
team_id("$TEAM_ID")
EOF

# Set up Git credentials
GIT_BASIC_AUTH=$(echo -n "$GIT_USERNAME:$GIT_TOKEN" | base64)

echo ""
echo "Initializing Match repository..."
export MATCH_PASSWORD=$MATCH_PASSWORD
export MATCH_GIT_BASIC_AUTHORIZATION=$GIT_BASIC_AUTH

# Initialize match
fastlane match init

echo ""
echo "Step 6: Generate Certificates and Profiles"
echo "------------------------------------------"
echo "We'll now generate certificates for different environments:"
echo ""

# Development certificate
echo "Generating development certificate..."
fastlane match development --readonly false

# App Store certificate
echo ""
echo "Generating App Store certificate..."
fastlane match appstore --readonly false

# Clean up
rm -f Matchfile.temp

echo ""
echo "Step 7: Save Configuration for CI/CD"
echo "------------------------------------"
echo ""
echo "✅ Match setup complete!"
echo ""
echo "Add these secrets to your CI/CD environment:"
echo ""
echo "GitHub Actions Secrets:"
echo "1. MATCH_PASSWORD: <your match password>"
echo "2. MATCH_GIT_BASIC_AUTHORIZATION: $GIT_BASIC_AUTH"
echo "3. MATCH_GIT_URL: $MATCH_REPO"
echo ""
echo "Environment Variables:"
echo "- APP_IDENTIFIER: $BUNDLE_ID"
echo "- TEAM_ID: $TEAM_ID"
echo "- APPLE_ID: $APPLE_ID"
echo ""
echo "⚠️  IMPORTANT SECURITY NOTES:"
echo "1. Never commit passwords or tokens to your repository"
echo "2. Keep your certificates repository private"
echo "3. Rotate your personal access token regularly"
echo "4. Use different passwords for different apps"
echo ""
echo "Your certificates are now stored in: $MATCH_REPO"
echo "You can now use 'fastlane match' in your CI/CD pipeline!"