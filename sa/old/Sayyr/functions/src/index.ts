import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import fetch from 'node-fetch';

// Initialize Firebase Admin
admin.initializeApp();

interface InfisicalAuthResponse {
  accessToken: string;
}

interface InfisicalSecretResponse {
  secret: {
    secretValue: string;
  };
}

interface CachedSecret {
  value: string;
  expiry: number;
}

class InfisicalService {
  private accessToken: string | null = null;
  private tokenExpiry: number = 0;
  private secretCache: Map<string, CachedSecret> = new Map();
  
  // Cache secrets for 5 minutes (300000 ms)
  private readonly SECRET_CACHE_TTL = 5 * 60 * 1000;
  
  // These should be set as environment variables in Firebase Functions
  private readonly clientId = functions.config().infisical?.client_id;
  private readonly clientSecret = functions.config().infisical?.client_secret;
  private readonly projectId = functions.config().infisical?.project_id;
  private readonly environment = functions.config().infisical?.environment || 'prod';
  private readonly siteUrl = functions.config().infisical?.site_url || 'https://app.infisical.com';

  private async authenticate(): Promise<void> {
    if (!this.clientId || !this.clientSecret) {
      throw new Error('Infisical credentials not configured');
    }

    try {
      const authUrl = `${this.siteUrl}/api/v1/auth/universal-auth/login`;
      const response = await fetch(authUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          clientId: this.clientId,
          clientSecret: this.clientSecret,
        }),
      });

      if (!response.ok) {
        throw new Error(`Authentication failed: ${response.status}`);
      }

      const data = await response.json() as InfisicalAuthResponse;
      this.accessToken = data.accessToken;
      // Set token expiry (assume 1 hour for safety)
      this.tokenExpiry = Date.now() + (55 * 60 * 1000); // 55 minutes
      
      console.log('Infisical authentication successful');
    } catch (error) {
      console.error('Infisical authentication failed:', error);
      throw error;
    }
  }

  private async ensureAuthenticated(): Promise<void> {
    if (!this.accessToken || Date.now() >= this.tokenExpiry) {
      await this.authenticate();
    }
  }

  async getSecret(keyName: string): Promise<string> {
    // Check cache first
    const cached = this.secretCache.get(keyName);
    if (cached && Date.now() < cached.expiry) {
      console.log(`Using cached secret for ${keyName}`);
      return cached.value;
    }

    await this.ensureAuthenticated();

    if (!this.accessToken) {
      throw new Error('Authentication failed');
    }

    try {
      const secretsUrl = `${this.siteUrl}/api/v3/secrets/raw/${keyName}?environment=${this.environment}&workspaceId=${this.projectId}`;
      const response = await fetch(secretsUrl, {
        method: 'GET',
        headers: {
          'Authorization': `Bearer ${this.accessToken}`,
          'Content-Type': 'application/json',
        },
      });

      if (!response.ok) {
        throw new Error(`Failed to get secret: ${response.status}`);
      }

      const data = await response.json() as InfisicalSecretResponse;
      const secretValue = data.secret.secretValue;

      // Cache the secret
      this.secretCache.set(keyName, {
        value: secretValue,
        expiry: Date.now() + this.SECRET_CACHE_TTL,
      });

      console.log(`Fetched and cached secret for ${keyName}`);
      return secretValue;
    } catch (error) {
      console.error(`Failed to get secret ${keyName}:`, error);
      throw error;
    }
  }

  clearCache(): void {
    this.secretCache.clear();
    console.log('Secret cache cleared');
  }
}

const infisicalService = new InfisicalService();

// Helper function for specific API keys
export const getGoogleMapsApiKey = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'The function must be called while authenticated.'
    );
  }

  try {
    const secretValue = await infisicalService.getSecret('GOOGLE_MAPS_API_KEY');
    return { value: secretValue };
  } catch (error) {
    console.error('Error getting Google Maps API key:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Unable to retrieve Google Maps API key',
      error
    );
  }
});

export const getGeminiApiKey = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'The function must be called while authenticated.'
    );
  }

  try {
    const secretValue = await infisicalService.getSecret('GEMINI_API_KEY');
    return { value: secretValue };
  } catch (error) {
    console.error('Error getting Gemini API key:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Unable to retrieve Gemini API key',
      error
    );
  }
});

// Admin function to clear the secret cache
// This can be called when you update secrets in Infisical
export const clearSecretCache = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'The function must be called while authenticated.'
    );
  }

  try {
    infisicalService.clearCache();
    return { success: true, message: 'Secret cache cleared successfully' };
  } catch (error) {
    console.error('Error clearing secret cache:', error);
    throw new functions.https.HttpsError(
      'internal',
      'Unable to clear secret cache',
      error
    );
  }
});