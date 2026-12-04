import 'package:farmer_consultant/features/products/data/product_datasource/product_datasource.dart';
import 'package:farmer_consultant/features/products/domain/entity/district_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/fertilizer_category_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/product_name.dart';
import 'package:farmer_consultant/features/products/domain/entity/state_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/submit_enquiry_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/taluka_entity.dart';
import 'package:farmer_consultant/features/products/domain/repository/product_repository.dart';

class ProductRepoImp implements ProductRepository {
  final ProductDatasource productDatasource;

  ProductRepoImp(this.productDatasource);

  @override
  Future<List<FertilizerCategoryEntity>> getProductList(
    String searchText,
  ) async {
    try {
      final result = await productDatasource.getProductList(searchText);

      return result;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ProductResponseEntity> getProductNameList(String searchText) async {
    try {
      return await productDatasource.getProductNameList(searchText);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<StateEntity>> getStates({required String userId}) async {
    return productDatasource.getStates(userId: userId);
  }

  @override
  Future<List<DistrictEntity>> getDistricts({
    required String userId,
    required String stateId,
  }) async {
    return productDatasource.getDistricts(userId: userId, stateId: stateId);
  }

  @override
  Future<List<TalukaEntity>> getTalukas({
    required String userId,
    required String districtId,
  }) async {
    return productDatasource.getTalukas(userId: userId, districtId: districtId);
  }

  @override
  Future<SubmitEnquiryEntity> submitEnquiry({
    required Map<String, String> params,
  }) async {
    return productDatasource.submitEnquiry(params: params);
  }
}
