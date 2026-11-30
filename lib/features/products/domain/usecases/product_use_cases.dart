import 'package:farmer_consultant/features/products/domain/entity/district_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/fertilizer_category_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/product_name.dart';
import 'package:farmer_consultant/features/products/domain/entity/state_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/submit_enquiry_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/taluka_entity.dart';
import 'package:farmer_consultant/features/products/domain/repository/product_repository.dart';

class ProductUseCases {
  final ProductRepository productRepository;

  ProductUseCases(this.productRepository);

  Future<List<FertilizerCategoryEntity>> getProductList(
    String searchText,
  ) async {
    return productRepository.getProductList(searchText);
  }

  Future<ProductResponseEntity> getProductNameList(String searchText) async {
    return productRepository.getProductNameList(searchText);
  }

  Future<List<StateEntity>> getStates({required String userId}) {
    return productRepository.getStates(userId: userId);
  }

  Future<List<DistrictEntity>> getDistricts({
    required String userId,
    required String stateId,
  }) {
    return productRepository.getDistricts(userId: userId, stateId: stateId);
  }

  Future<List<TalukaEntity>> getTalukas({
    required String userId,
    required String districtId,
  }) {
    return productRepository.getTalukas(userId: userId, districtId: districtId);
  }

  Future<SubmitEnquiryEntity> submitEnquiry({
    required Map<String, String> params,
  }) {
    return productRepository.submitEnquiry(params: params);
  }
}
