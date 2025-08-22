# iOS CI/CD Pipeline for TestFlight Deployment

This repository contains a complete CI/CD pipeline setup for automatically building and deploying iOS applications to Apple TestFlight using GitHub Actions and Fastlane.

## 🚀 Features

- **Automated TestFlight Deployment**: Push to main branch triggers automatic build and upload to TestFlight
- **Pull Request Checks**: Automated testing and linting on every PR
- **Code Signing Management**: Secure certificate and profile management using Fastlane Match
- **App Store Connect API**: Modern authentication using API keys (no 2FA issues)
- **Multiple Environments**: Support for development, staging, and production builds
- **Slack Notifications**: Optional integration for build status updates

## 📋 Prerequisites

Before setting up this pipeline, ensure you have:

1. **Apple Developer Account** with:
   - Admin or Account Holder role
   - Access to App Store Connect
   - Valid Apple Developer Program membership

2. **GitHub Repository** with:
   - Your iOS project code
   - Admin access to configure secrets

3. **Private Git Repository** for storing certificates (separate from your main repo)

4. **Local Development Environment** with:
   - macOS with Xcode installed
   - Ruby (comes with macOS)
   - Bundler (`gem install bundler`)

## 🛠️ Setup Instructions

### Step 1: Clone and Configure the Pipeline

```bash
# Clone this repository
git clone https://github.com/yourusername/ios-cicd-pipeline.git
cd ios-cicd-pipeline

# Copy files to your iOS project
cp -r fastlane /path/to/your/ios/project/
cp -r .github /path/to/your/ios/project/
cp Gemfile /path/to/your/ios/project/

# Navigate to your iOS project
cd /path/to/your/ios/project

# Install dependencies
bundle install
```

### Step 2: Set Up App Store Connect API Key

Run the provided setup script:

```bash
./scripts/setup_app_store_connect_api.sh
```

This script will guide you through:
1. Creating an API key in App Store Connect
2. Downloading the .p8 file
3. Encoding it for CI/CD use
4. Generating the necessary environment variables

### Step 3: Set Up Code Signing with Match

Run the Match setup script:

```bash
./scripts/setup_match.sh
```

This will help you:
1. Create a private repository for certificates
2. Generate certificates and provisioning profiles
3. Encrypt them with a password
4. Configure Match for your project

### Step 4: Configure GitHub Secrets

In your GitHub repository, go to **Settings → Secrets and variables → Actions** and add:

#### Required Secrets:

| Secret Name | Description | How to Get |
|------------|-------------|------------|
| `APP_STORE_CONNECT_API_KEY_ID` | Key ID from App Store Connect | From Step 2 |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID from App Store Connect | From Step 2 |
| `APP_STORE_CONNECT_API_KEY_CONTENT` | Base64 encoded .p8 file content | From Step 2 |
| `TEAM_ID` | Apple Developer Team ID | Apple Developer Account |
| `ITC_TEAM_ID` | App Store Connect Team ID | Usually same as TEAM_ID |
| `APP_IDENTIFIER` | Bundle ID (e.g., com.company.app) | Your app's bundle ID |
| `APP_APPLE_ID` | App ID from App Store Connect | App Store Connect |
| `APPLE_ID` | Your Apple ID email | Your Apple account |
| `MATCH_PASSWORD` | Password for Match encryption | From Step 3 |
| `MATCH_GIT_URL` | URL of certificates repository | From Step 3 |
| `MATCH_GIT_BASIC_AUTHORIZATION` | Base64 encoded credentials | See below |

#### Creating MATCH_GIT_BASIC_AUTHORIZATION:

```bash
echo -n 'your_github_username:your_personal_access_token' | base64
```

#### Optional Secrets:

| Secret Name | Description |
|------------|-------------|
| `SLACK_URL` | Slack webhook URL for notifications |
| `MATCH_GIT_BRANCH` | Branch for certificates (default: master) |

### Step 5: Update Fastlane Configuration

Edit the following files in your project:

1. **fastlane/Appfile**: Update with your app's information
2. **fastlane/Fastfile**: Customize build configurations and lanes
3. **fastlane/Matchfile**: Verify Match settings

Replace placeholder values:
- `YourApp.xcworkspace` → Your workspace name
- `YourApp.xcodeproj` → Your project name
- `YourApp` → Your scheme name
- `com.yourcompany.yourapp` → Your bundle identifier

## 🚦 Usage

### Automatic Deployment

Push to the `main` branch to trigger automatic TestFlight deployment:

```bash
git push origin main
```

### Manual Deployment

Trigger deployment manually from GitHub Actions:

1. Go to Actions tab in your repository
2. Select "Deploy to TestFlight" workflow
3. Click "Run workflow"
4. Choose the branch and lane (beta/test)

### Pull Request Checks

Every pull request will automatically:
- Run unit tests
- Check code style with SwiftLint
- Validate build configuration

## 📁 Project Structure

```
your-ios-project/
├── .github/
│   └── workflows/
│       ├── ios-testflight.yml    # Main deployment workflow
│       └── ios-pr-check.yml      # PR validation workflow
├── fastlane/
│   ├── Appfile                   # App-specific configuration
│   ├── Fastfile                  # Build and deployment lanes
│   └── Matchfile                 # Code signing configuration
├── scripts/
│   ├── setup_app_store_connect_api.sh
│   └── setup_match.sh
├── Gemfile                       # Ruby dependencies
└── README.md                     # This file
```

## 🔧 Customization

### Adding New Lanes

Edit `fastlane/Fastfile` to add custom lanes:

```ruby
lane :custom_build do
  # Your custom build steps
end
```

### Environment-Specific Builds

Create different schemes in Xcode for different environments, then update the Fastfile:

```ruby
lane :staging do
  build_app(scheme: "YourApp-Staging")
  upload_to_testflight(
    app_identifier: "com.yourcompany.yourapp.staging"
  )
end
```

### Build Number Management

The pipeline automatically increments build numbers. To use a custom strategy, modify in Fastfile:

```ruby
increment_build_number(
  build_number: ENV["BUILD_NUMBER"] || Time.now.to_i
)
```

## 🐛 Troubleshooting

### Common Issues

1. **"No certificate found" error**
   - Run `fastlane match appstore` locally to generate certificates
   - Ensure MATCH_PASSWORD is correct in GitHub Secrets

2. **"Invalid API key" error**
   - Verify the .p8 file content is correctly base64 encoded
   - Check API key permissions in App Store Connect

3. **"Profile doesn't match" error**
   - Run `fastlane match nuke distribution` to reset certificates
   - Regenerate with `fastlane match appstore`

4. **Build timeout**
   - Large projects may need increased timeout in workflow
   - Add `timeout-minutes: 180` to the build job

### Viewing Logs

1. Go to Actions tab in GitHub
2. Click on the failed workflow run
3. Expand the failed step to see detailed logs
4. Download artifacts for build logs and test results

## 🔐 Security Best Practices

1. **Never commit sensitive data**:
   - .p8 files
   - Passwords or tokens
   - .env files with real values

2. **Use GitHub Secrets** for all sensitive information

3. **Rotate credentials regularly**:
   - Personal access tokens
   - Match passwords
   - API keys

4. **Limit access**:
   - Keep certificate repository private
   - Use least-privilege API key permissions
   - Restrict GitHub Secret access

## 📚 Additional Resources

- [Fastlane Documentation](https://docs.fastlane.tools)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [App Store Connect API](https://developer.apple.com/documentation/appstoreconnectapi)
- [Code Signing Guide](https://developer.apple.com/support/code-signing/)

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.