import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'config_service.dart';

class GeminiService {
  String _apiKey = '';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';
  static const String _model = 'gemini-2.5-flash-lite';

  GeminiService([String? apiKey]) {
    if (apiKey != null) {
      _apiKey = apiKey;
    }
  }

  // Initialize API key from ConfigService
  Future<void> _ensureApiKey() async {
    if (_apiKey.isEmpty) {
      _apiKey = await ConfigService.instance.getGeminiApiKey();
    }
  }

  /// Converts a natural language query into Google Places API type and keywords.
  /// Returns parameters formatted for Google Maps Places API nearbysearch endpoint
  Future<String> convertToKeywords(String query, {LatLng? userLocation}) async {
    await _ensureApiKey();
    try {
      final String locationContext = userLocation != null
          ? "User is located near latitude ${userLocation.latitude}, longitude ${userLocation.longitude} in Saudi Arabia."
          : "User is likely in Saudi Arabia.";

      // Updated prompt to generate the proper format for Google Places API nearbysearch endpoint
      final String prompt = '''
Analyze the following search query (which may be in Arabic) and extract:
1. ONE most relevant place 'type' from the official Google Places API types list below
2. Several descriptive keywords in English that describe what the user is looking for
3. Recognize and include brand names as keywords when mentioned

Query: "$query"
$locationContext

OFFICIAL GOOGLE PLACES API TYPES (CHOOSE ONE):
amusement_park, aquarium, art_gallery, bakery, bar, book_store, cafe, 
meal_delivery, meal_takeaway, movie_theater, museum, park, restaurant, 
shopping_mall, stadium, store, tourist_attraction, zoo

Instructions:
1. Identify ONE primary place type from the list above that best matches the query
2. Identify ONE to THREE descriptive keywords in English that describe what the user wants
3. If a brand name is mentioned, include it as a keyword
4. Format your response EXACTLY like this example format: "type=cafe&keyword=quiet+study"

Example Input (Arabic): "مطاعم برجر لذيذة قريبة ورخيصة"
Example Output: "type=restaurant&keyword=burger+cheap"

Example Input (English): "quiet cafes for studying with wifi"
Example Output: "type=cafe&keyword=quiet+study+wifi"

Example Input (Arabic): "حدائق ومنتزهات للعائلات فيها ألعاب أطفال"
Example Output: "type=park&keyword=family+playground"

Example Input (English): "historical museums in Riyadh"
Example Output: "type=museum&keyword=historical+riyadh"

Example Input (English): "McDonald's near me"
Example Output: "type=restaurant&keyword=mcdonalds"

Example Input (Arabic): "ستاربكس قريب"
Example Output: "type=cafe&keyword=starbucks"

Example Input (English): "Nike store"
Example Output: "type=shoe_store&keyword=nike"

Example Input (Arabic): "محل زارا للملابس"
Example Output: "type=clothing_store&keyword=zara"

Example Input (English): "IKEA furniture store"
Example Output: "type=furniture_store&keyword=ikea"

Return ONLY the exact format with no additional text. Format the response to be used directly in a Google Maps Places API URL.
''';

      final response = await http.post(
        Uri.parse('$_baseUrl/$_model:generateContent?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1, // Lower temperature for more focused output
            'topK': 1, // Get the most likely result
            'topP': 0.9,
            'maxOutputTokens': 50, // Response should be relatively short
            'stopSequences': ["\n"], // Stop generation at newline if any
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Debug: Print the entire response structure
        debugPrint('Gemini API full response: ${jsonEncode(data)}');
        
        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {
          String result = data['candidates'][0]['content']['parts'][0]['text'];
          
          // Debug: Print raw result before cleaning
          debugPrint('Gemini raw result: "$result"');
          
          result = result
              .trim()
              .replaceAll('\n', '')
              .replaceAll('\r', ''); // Clean up potential newlines/whitespace

          // Debug: Print cleaned result
          debugPrint('Gemini cleaned result: "$result"');

          // Validate the response format
          if (result.contains("type=") && result.contains("&keyword=")) {
            debugPrint('Gemini extracted search parameters: "$result"');
            return "$result&radius=50000"; // Add 50km radius
          }
          
          // If the format is not correct but contains necessary parts, try to fix it
          final typePattern = RegExp(r'type[=:]\s*([a-z_]+)', caseSensitive: false);
          final keywordPattern = RegExp(r'keyword[=:]\s*([a-zA-Z0-9_\+\s]+)', caseSensitive: false);
          
          final typeMatch = typePattern.firstMatch(result);
          final keywordMatch = keywordPattern.firstMatch(result);
          
          debugPrint('Type match: ${typeMatch?.group(1)}');
          debugPrint('Keyword match: ${keywordMatch?.group(1)}');
          
          if (typeMatch != null && keywordMatch != null) {
            final placeType = typeMatch.group(1)!.trim();
            final keywords = keywordMatch.group(1)!.trim().replaceAll(' ', '+');
            
            final formattedResult = "type=$placeType&keyword=$keywords&radius=50000";
            debugPrint('Formatted result: "$formattedResult"');
            
            // Return in the proper URL parameter format with 50km radius
            return formattedResult;
          }

          debugPrint('Gemini response format incorrect: "$result"');
          return query; // Fallback to original query
        }
        debugPrint('Gemini Keyword Conversion failed: Unexpected response format.');
        debugPrint('Response data structure: ${data.keys.toList()}');
        return query; // Return original query if response format is unexpected
      } else {
        debugPrint(
            'Gemini API error (convertToKeywords): ${response.statusCode} - ${response.body}');
        return query; // Return original query if there's an API error
      }
    } catch (e) {
      debugPrint('Exception in convertToKeywords: $e');
      return query; // Return original query if there's an exception
    }
  }
}
