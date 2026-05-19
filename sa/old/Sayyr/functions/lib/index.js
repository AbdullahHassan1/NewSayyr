"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.clearSecretCache = exports.getGeminiApiKey = exports.getGoogleMapsApiKey = void 0;
const functions = require("firebase-functions");
const admin = require("firebase-admin");
const node_fetch_1 = require("node-fetch");
// Initialize Firebase Admin
admin.initializeApp();
class InfisicalService {
    constructor() {
        var _a, _b, _c, _d, _e;
        this.accessToken = null;
        this.tokenExpiry = 0;
        this.secretCache = new Map();
        // Cache secrets for 5 minutes (300000 ms)
        this.SECRET_CACHE_TTL = 5 * 60 * 1000;
        // These should be set as environment variables in Firebase Functions
        this.clientId = (_a = functions.config().infisical) === null || _a === void 0 ? void 0 : _a.client_id;
        this.clientSecret = (_b = functions.config().infisical) === null || _b === void 0 ? void 0 : _b.client_secret;
        this.projectId = (_c = functions.config().infisical) === null || _c === void 0 ? void 0 : _c.project_id;
        this.environment = ((_d = functions.config().infisical) === null || _d === void 0 ? void 0 : _d.environment) || 'prod';
        this.siteUrl = ((_e = functions.config().infisical) === null || _e === void 0 ? void 0 : _e.site_url) || 'https://app.infisical.com';
    }
    async authenticate() {
        if (!this.clientId || !this.clientSecret) {
            throw new Error('Infisical credentials not configured');
        }
        try {
            const authUrl = `${this.siteUrl}/api/v1/auth/universal-auth/login`;
            const response = await (0, node_fetch_1.default)(authUrl, {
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
            const data = await response.json();
            this.accessToken = data.accessToken;
            // Set token expiry (assume 1 hour for safety)
            this.tokenExpiry = Date.now() + (55 * 60 * 1000); // 55 minutes
            console.log('Infisical authentication successful');
        }
        catch (error) {
            console.error('Infisical authentication failed:', error);
            throw error;
        }
    }
    async ensureAuthenticated() {
        if (!this.accessToken || Date.now() >= this.tokenExpiry) {
            await this.authenticate();
        }
    }
    async getSecret(keyName) {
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
            const response = await (0, node_fetch_1.default)(secretsUrl, {
                method: 'GET',
                headers: {
                    'Authorization': `Bearer ${this.accessToken}`,
                    'Content-Type': 'application/json',
                },
            });
            if (!response.ok) {
                throw new Error(`Failed to get secret: ${response.status}`);
            }
            const data = await response.json();
            const secretValue = data.secret.secretValue;
            // Cache the secret
            this.secretCache.set(keyName, {
                value: secretValue,
                expiry: Date.now() + this.SECRET_CACHE_TTL,
            });
            console.log(`Fetched and cached secret for ${keyName}`);
            return secretValue;
        }
        catch (error) {
            console.error(`Failed to get secret ${keyName}:`, error);
            throw error;
        }
    }
    clearCache() {
        this.secretCache.clear();
        console.log('Secret cache cleared');
    }
}
const infisicalService = new InfisicalService();
// Helper function for specific API keys
exports.getGoogleMapsApiKey = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }
    try {
        const secretValue = await infisicalService.getSecret('GOOGLE_MAPS_API_KEY');
        return { value: secretValue };
    }
    catch (error) {
        console.error('Error getting Google Maps API key:', error);
        throw new functions.https.HttpsError('internal', 'Unable to retrieve Google Maps API key', error);
    }
});
exports.getGeminiApiKey = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }
    try {
        const secretValue = await infisicalService.getSecret('GEMINI_API_KEY');
        return { value: secretValue };
    }
    catch (error) {
        console.error('Error getting Gemini API key:', error);
        throw new functions.https.HttpsError('internal', 'Unable to retrieve Gemini API key', error);
    }
});
// Admin function to clear the secret cache
// This can be called when you update secrets in Infisical
exports.clearSecretCache = functions.https.onCall(async (data, context) => {
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }
    try {
        infisicalService.clearCache();
        return { success: true, message: 'Secret cache cleared successfully' };
    }
    catch (error) {
        console.error('Error clearing secret cache:', error);
        throw new functions.https.HttpsError('internal', 'Unable to clear secret cache', error);
    }
});
//# sourceMappingURL=index.js.map