import 'package:cloud_functions/cloud_functions.dart';

class AIAssistantService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<Map<String, dynamic>> analyzeDealRequest({
    required String customerBusinessType,
    required String propertyType,
    required String location,
    required double budget,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiDealAnalyzer');
      final response = await callable.call(<String, dynamic>{
        'business_type': customerBusinessType,
        'property_type': propertyType,
        'location': location,
        'budget': budget,
      });

      return {
        'success': true,
        'analysis': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> generateFeasibilityReport({
    required String propertyId,
    required String businessType,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiFeasibilityReport');
      final response = await callable.call(<String, dynamic>{
        'property_id': propertyId,
        'business_type': businessType,
      });

      return {
        'success': true,
        'report': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<List<Map<String, dynamic>>> suggestProperties({
    required String businessType,
    required String preferredLocation,
    required double budgetMin,
    required double budgetMax,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiPropertySuggestions');
      final response = await callable.call(<String, dynamic>{
        'business_type': businessType,
        'location': preferredLocation,
        'budget_min': budgetMin,
        'budget_max': budgetMax,
      });

      return List<Map<String, dynamic>>.from(response.data['suggestions'] ?? []);
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> predictDemandTrends({
    required String location,
    required String propertyType,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiDemandPredictor');
      final response = await callable.call(<String, dynamic>{
        'location': location,
        'property_type': propertyType,
      });

      return {
        'success': true,
        'trends': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<String> generatePropertyDescription({
    required String propertyType,
    required double areaSqft,
    required String location,
    required List<String> amenities,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiDescriptionGenerator');
      final response = await callable.call(<String, dynamic>{
        'property_type': propertyType,
        'area_sqft': areaSqft,
        'location': location,
        'amenities': amenities,
      });

      return response.data['description'] ?? '';
    } catch (e) {
      return '';
    }
  }

  Future<Map<String, dynamic>> getChatSuggestions({
    required String customerQuery,
    required String propertyDetails,
  }) async {
    try {
      final HttpsCallable callable = _functions.httpsCallable('aiChatAssistant');
      final response = await callable.call(<String, dynamic>{
        'customer_query': customerQuery,
        'property_details': propertyDetails,
      });

      return {
        'success': true,
        'suggestions': response.data['suggestions'] ?? [],
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}
