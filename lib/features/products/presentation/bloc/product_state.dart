import 'package:equatable/equatable.dart';
import 'package:farmer_consultant/features/products/domain/entity/district_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/fertilizer_category_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/product_name.dart';
import 'package:farmer_consultant/features/products/domain/entity/state_entity.dart';
import 'package:farmer_consultant/features/products/domain/entity/taluka_entity.dart';

enum EnquiryStatus { initial, loading, success, error }

enum ProductStatus {
  initial,
  loading,
  success,
  failure,
  productNameLoading,
  productNameSuccess,
}

enum SubmitEnquiryStatus { initial, loading, success, error }

class ProductState extends Equatable {
  final ProductStatus productStatus;
  final List<FertilizerCategoryEntity> fertilizerCategoryList;
  final List<ProductEntityy> productNames;
  final String message;

  final EnquiryStatus stateStatus;
  final EnquiryStatus districtStatus;
  final EnquiryStatus talukaStatus;

  final SubmitEnquiryStatus submitStatus;

  final List<StateEntity> states;
  final List<DistrictEntity> districts;
  final List<TalukaEntity> talukas;

  const ProductState({
    this.productStatus = ProductStatus.initial,
    this.fertilizerCategoryList = const [],
    this.message = '',
    this.productNames = const [],
    this.stateStatus = EnquiryStatus.initial,
    this.districtStatus = EnquiryStatus.initial,
    this.talukaStatus = EnquiryStatus.initial,
    this.submitStatus = SubmitEnquiryStatus.initial,
    this.states = const [],
    this.districts = const [],
    this.talukas = const [],
  });

  ProductState copyWith({
    ProductStatus? productStatus,
    List<FertilizerCategoryEntity>? fertilizerCategoryList,
    List<ProductEntityy>? productNames,
    String? message,
    EnquiryStatus? stateStatus,
    EnquiryStatus? districtStatus,
    EnquiryStatus? talukaStatus,
    SubmitEnquiryStatus? submitStatus,
    List<StateEntity>? states,
    List<DistrictEntity>? districts,
    List<TalukaEntity>? talukas,
  }) {
    return ProductState(
      productStatus: productStatus ?? this.productStatus,
      fertilizerCategoryList:
          fertilizerCategoryList ?? this.fertilizerCategoryList,
      productNames: productNames ?? this.productNames,
      message: message ?? this.message,
      stateStatus: stateStatus ?? this.stateStatus,
      districtStatus: districtStatus ?? this.districtStatus,
      talukaStatus: talukaStatus ?? this.talukaStatus,
      submitStatus: submitStatus ?? this.submitStatus,
      states: states ?? this.states,
      districts: districts ?? this.districts,
      talukas: talukas ?? this.talukas,
    );
  }

  @override
  List<Object?> get props => [
    productStatus,
    fertilizerCategoryList,
    message,
    productNames,
    stateStatus,
    districtStatus,
    talukaStatus,
    submitStatus,
    states,
    districts,
    talukas,
  ];
}
