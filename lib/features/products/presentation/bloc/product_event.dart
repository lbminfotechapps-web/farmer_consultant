import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class ProductListingEvent extends ProductEvent {
  final String searchText;

  const ProductListingEvent(this.searchText);

  @override
  List<Object?> get props => [searchText];
}

class ProductNameListingEvent extends ProductEvent {
  final String searchText;

  const ProductNameListingEvent(this.searchText);

  @override
  List<Object?> get props => [searchText];
}

class GetStatesEvent extends ProductEvent {
  final String userId;

  const GetStatesEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class GetDistrictsEvent extends ProductEvent {
  final String userId;
  final String stateId;

  const GetDistrictsEvent({required this.userId, required this.stateId});

  @override
  List<Object?> get props => [userId, stateId];
}

class GetTalukasEvent extends ProductEvent {
  final String userId;
  final String districtId;

  const GetTalukasEvent({required this.userId, required this.districtId});

  @override
  List<Object?> get props => [userId, districtId];
}

class SubmitEnquiryEvent extends ProductEvent {
  final Map<String, String> params;

  const SubmitEnquiryEvent({required this.params});

  @override
  List<Object?> get props => [params];
}
