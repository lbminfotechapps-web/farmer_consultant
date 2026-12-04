import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:farmer_consultant/core/api_constant/api_client.dart';
import 'package:farmer_consultant/core/api_constant/dio_client.dart';
import 'package:farmer_consultant/features/products/data/model/district_model.dart';
import 'package:farmer_consultant/features/products/data/model/fertilizer_category_model.dart';
import 'package:farmer_consultant/features/products/data/model/product_name_model.dart';
import 'package:farmer_consultant/features/products/data/model/state_model.dart';
import 'package:farmer_consultant/features/products/data/model/submit_enquiry_response_model.dart';
import 'package:farmer_consultant/features/products/data/model/taluka_model.dart';
import 'package:flutter/foundation.dart';

class ProductDatasource {
  final DioClient dioClient;

  ProductDatasource(this.dioClient);

  Future<List<FertilizerCategoryModel>> getProductList(
    String searchText,
  ) async {
    try {
      final formData = FormData.fromMap({'searchText': searchText});

      final response = await dioClient.client.post(
        ApiClient.getCategoryproductDetails,
        data: formData,
      );

      print('Product API Status Code: ${response.statusCode}');
      print('Product API Response: ${response.data}');

      dynamic responseData = response.data;

      // Sometimes Dio returns JSON as String
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData is! Map<String, dynamic>) {
        throw Exception('Invalid product API response');
      }

      final bool status = responseData['status'] == true;

      if (!status) {
        throw Exception(
          responseData['message']?.toString() ?? 'Failed to fetch product list',
        );
      }

      final result = responseData['result'];

      if (result is! List) {
        return [];
      }

      return result
          .whereType<Map<String, dynamic>>()
          .map((json) => FertilizerCategoryModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      print('Product API Dio Error: ${e.message}');
      print('Product API Error Response: ${e.response?.data}');

      throw Exception(
        e.response?.data?['message']?.toString() ??
            e.message ??
            'Something went wrong while fetching products',
      );
    } catch (e) {
      print('Product API Error: $e');
      rethrow;
    }
  }

  Future<ProductResponseModel> getProductNameList(String searchText) async {
    try {
      final formData = FormData.fromMap({'searchText': searchText});

      final response = await dioClient.client.post(
        ApiClient.getProductName,
        data: formData,
      );

      debugPrint('Product Search Status Code: ${response.statusCode}');

      debugPrint('Product Search Response: ${response.data}');

      dynamic responseData = response.data;

      // Dio may sometimes return JSON String
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData is! Map) {
        throw Exception('Invalid product API response');
      }

      final Map<String, dynamic> json = Map<String, dynamic>.from(responseData);

      return ProductResponseModel.fromJson(json);
    } on DioException catch (e) {
      debugPrint('Product Search Dio Error: ${e.message}');

      debugPrint(
        'Product Search Error Response: '
        '${e.response?.data}',
      );

      throw Exception(
        e.response?.data is Map
            ? e.response?.data['message']?.toString() ??
                  'Something went wrong while searching products'
            : e.message ?? 'Something went wrong while searching products',
      );
    } catch (e) {
      debugPrint('Product Search Error: $e');

      rethrow;
    }
  }

  Future<List<StateModel>> getStates({required String userId}) async {
    try {
      print('');
      print('========== GET STATES ==========');
      print('USER ID: $userId');

      final Response response = await dioClient.client.post(
        ApiClient.getState,
        data: FormData.fromMap({'user_id': userId}),
      );

      print('STATE RESPONSE: ${response.data}');
      print('STATE RESPONSE TYPE: ${response.data.runtimeType}');

      final List<dynamic> list = _extractList(response.data);

      print('STATE LIST LENGTH: ${list.length}');

      final List<StateModel> result = [];

      for (final item in list) {
        if (item is Map) {
          final model = StateModel.fromJson(Map<String, dynamic>.from(item));

          print('STATE -> id=${model.id}, name=${model.name}');

          if (model.id.isNotEmpty && model.name.isNotEmpty) {
            result.add(model);
          }
        }
      }

      print('FINAL STATE COUNT: ${result.length}');
      print('================================');

      return result;
    } catch (e, stackTrace) {
      print('GET STATES ERROR: $e');
      print(stackTrace);
      rethrow;
    }
  }

  Future<List<DistrictModel>> getDistricts({
    required String userId,
    required String stateId,
  }) async {
    try {
      print('');
      print('========== GET DISTRICTS ==========');
      print('USER ID : $userId');
      print('STATE ID: $stateId');

      final Response response = await dioClient.client.post(
        ApiClient.getDistrictTaluka,
        data: FormData.fromMap({'farmerId': userId, 'state_id': stateId}),
      );

      print('DISTRICT RESPONSE: ${response.data}');
      print(
        'DISTRICT RESPONSE TYPE: '
        '${response.data.runtimeType}',
      );

      final List<dynamic> list = _extractList(response.data);

      print('DISTRICT LIST LENGTH: ${list.length}');

      final List<DistrictModel> result = [];

      for (final item in list) {
        if (item is Map) {
          final model = DistrictModel.fromJson(Map<String, dynamic>.from(item));

          print(
            'DISTRICT -> id=${model.id}, '
            'name=${model.name}',
          );

          if (model.id.isNotEmpty && model.name.isNotEmpty) {
            result.add(model);
          }
        }
      }

      print('FINAL DISTRICT COUNT: ${result.length}');
      print('====================================');

      return result;
    } catch (e, stackTrace) {
      print('GET DISTRICTS ERROR: $e');
      print(stackTrace);
      rethrow;
    }
  }

  Future<List<TalukaModel>> getTalukas({
    required String userId,
    required String districtId,
  }) async {
    try {
      print('');
      print('========== GET TALUKAS ==========');
      print('USER ID    : $userId');
      print('DISTRICT ID: $districtId');

      final Response response = await dioClient.client.post(
        ApiClient.getDistrictTaluka,
        data: FormData.fromMap({'farmerId': userId, 'dist_id': districtId}),
      );

      print('TALUKA RESPONSE: ${response.data}');
      print(
        'TALUKA RESPONSE TYPE: '
        '${response.data.runtimeType}',
      );

      dynamic responseData = response.data;

      // API is returning JSON as String
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      final List<TalukaModel> result = [];

      if (responseData is List) {
        for (final districtItem in responseData) {
          if (districtItem is! Map) {
            continue;
          }

          final Map<String, dynamic> district = Map<String, dynamic>.from(
            districtItem,
          );

          // Find the selected district
          final String responseDistrictId =
              district['fld_dist_id']?.toString() ?? '';

          print('DISTRICT FROM RESPONSE: $responseDistrictId');

          if (responseDistrictId != districtId) {
            continue;
          }

          // IMPORTANT:
          // Talukas are inside the "taluka" array
          final dynamic talukaData = district['taluka'];

          if (talukaData is! List) {
            print('NO TALUKA LIST FOUND');
            continue;
          }

          print('TALUKA LIST LENGTH: ${talukaData.length}');

          for (final talukaItem in talukaData) {
            if (talukaItem is! Map) {
              continue;
            }

            final model = TalukaModel.fromJson(
              Map<String, dynamic>.from(talukaItem),
            );

            print(
              'TALUKA -> id=${model.talukaId}, '
              'name=${model.name}',
            );

            if (model.talukaId.isNotEmpty && model.name.isNotEmpty) {
              result.add(model);
            }
          }
        }
      }

      print('FINAL TALUKA COUNT: ${result.length}');
      print('=================================');

      return result;
    } catch (e, stackTrace) {
      print('GET TALUKAS ERROR: $e');
      print(stackTrace);
      rethrow;
    }
  }


  Future<SubmitEnquiryResponseModel> submitEnquiry({
  required Map<String, String> params,
}) async {
  try {
    print('');
    print('========== SUBMIT ENQUIRY ==========');
    print('PARAMS: $params');

    final Response response = await dioClient.client.post(
      ApiClient.submitEnquiryDetails,

      // IMPORTANT:
      // API expects form-data
      data: FormData.fromMap(params),
    );

    print('SUBMIT RESPONSE: ${response.data}');
    print('SUBMIT RESPONSE TYPE: ${response.data.runtimeType}');

    dynamic responseData = response.data;

    // API may return JSON as String
    if (responseData is String) {
      responseData = jsonDecode(responseData);
    }

    if (responseData is Map) {
      return SubmitEnquiryResponseModel.fromJson(
        Map<String, dynamic>.from(responseData),
      );
    }

    throw Exception(
      'Invalid submit enquiry response: $responseData',
    );
  } catch (e, stackTrace) {
    print('SUBMIT ENQUIRY ERROR: $e');
    print(stackTrace);
    rethrow;
  }
}

  List<dynamic> _extractList(dynamic responseData) {
    // API returned JSON as String
    if (responseData is String) {
      try {
        final decoded = jsonDecode(responseData);

        // Direct List
        if (decoded is List) {
          return decoded;
        }

        // Map containing result/data/etc.
        if (decoded is Map) {
          return _extractList(decoded);
        }
      } catch (e) {
        print('JSON DECODE ERROR: $e');
      }

      return [];
    }

    // API already returned List
    if (responseData is List) {
      return responseData;
    }

    // API returned Map
    if (responseData is Map) {
      final Map<String, dynamic> map = Map<String, dynamic>.from(responseData);

      final possibleKeys = [
        'result',
        'data',
        'states',
        'state',
        'district',
        'districts',
        'taluka',
        'talukas',
      ];

      for (final key in possibleKeys) {
        final value = map[key];

        if (value is List) {
          return value;
        }
      }
    }

    return [];
  }
}
