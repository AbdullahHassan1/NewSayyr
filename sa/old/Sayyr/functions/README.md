# Firebase Functions Setup for Sayyr

This document explains how to set up and deploy Firebase Functions to handle Infisical API key retrieval securely.

## Overview

Instead of making direct calls to Infisical from the Flutter client (which would expose sensitive credentials), we use Firebase Functions as a secure proxy. The client app calls Firebase Functions, which then retrieves the API keys from Infisical.

## Architecture

```
Flutter App → Firebase Auth → Firebase Functions → Infisical → API Keys
```

## Setup Instructions

### 1. Install Dependencies

Navigate to the functions directory and install the required packages:

```bash
cd functions
npm install
```

### 2. Configure Environment Variables

Set up your Infisical credentials as Firebase Functions environment variables:

```bash
firebase functions:config:set \
  infisical.client_id="your_infisical_client_id" \
  infisical.client_secret="your_infisical_client_secret" \
  infisical.project_id="your_infisical_project_id" \
  infisical.environment="prod" \
  infisical.site_url="https://app.infisical.com"
```

Replace the values with your actual Infisical credentials:
- `client_id`: Your Infisical Machine Identity Client ID
- `client_secret`: Your Infisical Machine Identity Client Secret  
- `project_id`: Your Infisical Project ID
- `environment`: The environment to fetch secrets from (e.g., "prod", "dev", "staging")
- `site_url`: Your Infisical instance URL (default: https://app.infisical.com)

### 3. Set up Infisical Secrets

In your Infisical dashboard, make sure you have the following secrets configured:
- `GOOGLE_MAPS_API_KEY`: Your Google Maps API key
- `GEMINI_API_KEY`: Your Google Gemini API key

### 4. Build and Deploy

Build the TypeScript code and deploy the functions:

```bash
# Build the functions
npm run build

# Deploy to Firebase
firebase deploy --only functions
```

### 5. Update Flutter Dependencies

Make sure your Flutter app has the required dependency in `pubspec.yaml`:

```yaml
dependencies:
  cloud_functions: ^5.0.4
```

Then run:

```bash
flutter pub get
```

## Security Features

1. **Authentication Required**: All functions require the user to be authenticated with Firebase Auth
2. **Server-side Credentials**: Infisical credentials are stored securely on the server
3. **Token Caching**: Access tokens are cached to reduce authentication requests
4. **Fallback Support**: If the function fails, the app falls back to hardcoded keys

## Available Functions

### `getApiKey`
Generic function to retrieve any API key from Infisical.

**Parameters:**
- `keyName` (string): The name of the secret in Infisical

**Returns:**
- `value` (string): The secret value

### `getGoogleMapsApiKey`
Dedicated function to retrieve the Google Maps API key.

**Returns:**
- `value` (string): The Google Maps API key

### `getGeminiApiKey`
Dedicated function to retrieve the Gemini API key.

**Returns:**
- `value` (string): The Gemini API key

## Usage in Flutter

The `ConfigService` automatically handles calling these functions:

```dart
// Initialize the service (done in main.dart)
await ConfigService.instance.initialize();

// Get API keys
final googleMapsKey = await ConfigService.instance.getGoogleMapsApiKey();
final geminiKey = await ConfigService.instance.getGeminiApiKey();
```

## Local Development

To test functions locally:

```bash
# Start the Firebase emulator
npm run serve

# In another terminal, set the Flutter app to use the emulator
# Add this to your Flutter app initialization:
// FirebaseFunctions.instance.useFunctionsEmulator('localhost', 5001);
```

## Troubleshooting

### Function Deployment Issues
- Ensure you have the correct Firebase project selected: `firebase use <project-id>`
- Check that your Firebase plan supports Cloud Functions
- Verify your environment variables are set correctly: `firebase functions:config:get`

### Authentication Errors
- Make sure users are signed in before calling the functions
- Check Firebase Auth rules and configuration

### Infisical Connection Issues
- Verify your Infisical credentials are correct
- Check that your Machine Identity has the required permissions
- Ensure the project ID and environment are correct

### Function Timeouts
- The functions have built-in token caching to reduce API calls
- If you're still experiencing timeouts, check your Infisical instance status

## Environment Variables Reference

| Variable | Description | Example |
|----------|-------------|---------|
| `infisical.client_id` | Infisical Machine Identity Client ID | `your_client_id` |
| `infisical.client_secret` | Infisical Machine Identity Client Secret | `your_client_secret` |
| `infisical.project_id` | Infisical Project ID | `your_project_id` |
| `infisical.environment` | Environment to fetch from | `prod` |
| `infisical.site_url` | Infisical instance URL | `https://app.infisical.com` |