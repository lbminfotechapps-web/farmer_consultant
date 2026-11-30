import 'dart:async';

import 'package:farmer_consultant/features/products/domain/entity/product_name.dart';
import 'package:farmer_consultant/features/products/domain/usecases/product_use_cases.dart';
import 'package:farmer_consultant/features/products/presentation/bloc/product_event.dart';
import 'package:farmer_consultant/features/products/presentation/bloc/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductUseCases productUseCases;

  ProductBloc(this.productUseCases) : super(const ProductState()) {
    on<ProductListingEvent>(_onGetProductListing);
    on<ProductNameListingEvent>(_onGetProductNameListing);
        on<GetStatesEvent>(_onGetStates);
    on<GetDistrictsEvent>(_onGetDistricts);
    on<GetTalukasEvent>(_onGetTalukas);
    on<SubmitEnquiryEvent>(_onSubmitEnquiry);
  }


    Future<void> _onGetStates(
    GetStatesEvent event,
    Emitter<ProductState> emit,
  ) async {
    debugPrint(
      'GET STATES -> userId=${event.userId}',
    );

    emit(
      state.copyWith(
        stateStatus: EnquiryStatus.loading,
        districts: const [],
        talukas: const [],
        districtStatus: EnquiryStatus.initial,
        talukaStatus: EnquiryStatus.initial,
        message: '',
      ),
    );

    try {
      final states = await productUseCases.getStates(
        userId: event.userId,
      );

      debugPrint(
        'GET STATES SUCCESS -> ${states.length}',
      );

      for (final item in states) {
        debugPrint(
          'STATE: ${item.id} -> ${item.name}',
        );
      }

      emit(
        state.copyWith(
          stateStatus: EnquiryStatus.success,
          states: states,
          message: '',
        ),
      );
    } catch (e) {
      debugPrint(
        'GET STATES ERROR = $e',
      );

      emit(
        state.copyWith(
          stateStatus: EnquiryStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGetDistricts(
    GetDistrictsEvent event,
    Emitter<ProductState> emit,
  ) async {
    debugPrint(
      'GET DISTRICTS -> '
      'userId=${event.userId}, '
      'stateId=${event.stateId}',
    );

    emit(
      state.copyWith(
        districtStatus: EnquiryStatus.loading,
        districts: const [],
        talukas: const [],
        talukaStatus: EnquiryStatus.initial,
        message: '',
      ),
    );

    try {
      final districts = await productUseCases.getDistricts(
        userId: event.userId,
        stateId: event.stateId,
      );

      debugPrint(
        'GET DISTRICTS SUCCESS -> ${districts.length}',
      );

      emit(
        state.copyWith(
          districtStatus: EnquiryStatus.success,
          districts: districts,
          message: '',
        ),
      );
    } catch (e) {
      debugPrint(
        'GET DISTRICTS ERROR = $e',
      );

      emit(
        state.copyWith(
          districtStatus: EnquiryStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGetTalukas(
    GetTalukasEvent event,
    Emitter<ProductState> emit,
  ) async {
    debugPrint(
      'GET TALUKAS -> '
      'userId=${event.userId}, '
      'districtId=${event.districtId}',
    );

    emit(
      state.copyWith(
        talukaStatus: EnquiryStatus.loading,
        talukas: const [],
        message: '',
      ),
    );

    try {
      final talukas = await productUseCases.getTalukas(
        userId: event.userId,
        districtId: event.districtId,
      );

      debugPrint(
        'GET TALUKAS SUCCESS -> ${talukas.length}',
      );

      emit(
        state.copyWith(
          talukaStatus: EnquiryStatus.success,
          talukas: talukas,
          message: '',
        ),
      );
    } catch (e) {
      debugPrint(
        'GET TALUKAS ERROR = $e',
      );

      emit(
        state.copyWith(
          talukaStatus: EnquiryStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubmitEnquiry(
    SubmitEnquiryEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: SubmitEnquiryStatus.loading,
        message: '',
      ),
    );

    try {
      final response = await productUseCases.submitEnquiry(
        params: event.params,
      );

      if (response.status) {
        emit(
          state.copyWith(
            submitStatus: SubmitEnquiryStatus.success,
            message:
                response.message.isNotEmpty
                    ? response.message
                    : 'Record Submitted Successfully',
          ),
        );
      } else {
        emit(
          state.copyWith(
            submitStatus: SubmitEnquiryStatus.error,
            message:
                response.message.isNotEmpty
                    ? response.message
                    : 'Something Went Wrong',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          submitStatus: SubmitEnquiryStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGetProductListing(
    ProductListingEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(productStatus: ProductStatus.loading, message: ''));

    try {
      final response = await productUseCases.getProductList(event.searchText);

      debugPrint('Product response: $response');

      emit(
        state.copyWith(
          productStatus: ProductStatus.success,
          fertilizerCategoryList: response,
          message: '',
        ),
      );
    } catch (e) {
      debugPrint('Product error: $e');

      emit(
        state.copyWith(
          productStatus: ProductStatus.failure,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> _onGetProductNameListing(
    ProductNameListingEvent event,
    Emitter<ProductState> emit,
  ) async {
    final String searchText = event.searchText.trim();

    debugPrint('PRODUCT SEARCH TEXT: "$searchText"');

    // ============================================================
    // EMPTY SEARCH - CLEAR SEARCH RESULTS
    // ============================================================
    if (searchText.isEmpty) {
      emit(
        state.copyWith(
          productStatus: ProductStatus.productNameSuccess,
          productNames: const [],
          message: '',
        ),
      );

      return;
    }

    // ============================================================
    // LOADING
    // ============================================================
    emit(
      state.copyWith(
        productStatus: ProductStatus.productNameLoading,
        productNames: const [],
        message: '',
      ),
    );

    try {
      // IMPORTANT:
      // Use ProductResponseEntity, NOT ProductEntity
      final ProductResponseEntity response = await productUseCases
          .getProductNameList(searchText);

      debugPrint('SEARCH STATUS: ${response.status}');

      debugPrint('SEARCH MESSAGE: ${response.message}');

      debugPrint('SEARCH PRODUCT COUNT: ${response.products.length}');

      for (final product in response.products) {
        debugPrint(
          'SEARCH PRODUCT: '
          'ID=${product.productId}, '
          'NAME=${product.productName}',
        );
      }

      // ============================================================
      // SUCCESS
      // ============================================================
      emit(
        state.copyWith(
          productStatus: ProductStatus.productNameSuccess,
          productNames: response.products,
          message: response.message,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('PRODUCT SEARCH BLOC ERROR: $e');

      debugPrint('PRODUCT SEARCH STACKTRACE: $stackTrace');

      emit(
        state.copyWith(
          productStatus: ProductStatus.failure,
          productNames: const [],
          message: e.toString(),
        ),
      );
    }
  }
}
