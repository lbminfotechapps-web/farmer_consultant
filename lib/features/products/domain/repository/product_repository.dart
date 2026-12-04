
import 'package:farmer_consultant/features/products/domain/entity/district_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/fertilizer_category_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/product_name.dart';
import 'package:farmer_consultant/features/products/domain/entity/state_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/submit_enquiry_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/taluka_entity.dart';

abstract class ProductRepository {
  Future<List<FertilizerCategoryEntity>> getProductList(String searchText);

   Future<ProductResponseEntity> getProductNameList(String searchText);

     Future<List<StateEntity>> getStates({
    required String userId,
  });

  Future<List<DistrictEntity>> getDistricts({
    required String userId,
    required String stateId,
  });

  Future<List<TalukaEntity>> getTalukas({
    required String userId,
    required String districtId,
  });

  Future<SubmitEnquiryEntity> submitEnquiry({
    required Map<String, String> params,
  });
}
