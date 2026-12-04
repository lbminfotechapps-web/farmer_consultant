import 'package:farmer_consultant/features/login/domain/entity/login_entity.dart';

class LoginModel extends LoginEntity {
  const LoginModel({
    required super.status,
    required super.message,
    required super.farmerId,
    required super.farmerName,
    required super.mobileNo,
    required super.address,
    required super.taluka,
    required super.state,
    super.stateId,
    super.districtId,
    super.talukaId,
    super.district,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    final result = json['result'] is Map
        ? Map<String, dynamic>.from(json['result'])
        : <String, dynamic>{};

    return LoginModel(
      status:
          json['status'] == true ||
          json['status']?.toString().toLowerCase() == 'true',
      message: json['message']?.toString() ?? '',
      farmerId: result['fld_farmer_id']?.toString() ?? '',
      farmerName: result['fld_farmer_name']?.toString() ?? '',
      mobileNo: result['fld_mobile_no']?.toString() ?? '',
      address: result['fld_address']?.toString() ?? '',
      taluka: result['taluka_name']?.toString() ?? '',
      state: result['state_name']?.toString() ?? '',
      stateId: result['fld_state_id']?.toString() ?? '',
      districtId: result['fld_dist_id']?.toString() ?? '',
      talukaId: result['fld_taluka_id']?.toString() ?? '',
      district: result['dist_name']?.toString() ?? '',
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'result': {
        'fld_farmer_id': farmerId,
        'fld_farmer_name': farmerName,
        'fld_mobile_no': mobileNo,
        'fld_address': address,
        'taluka_name': taluka,
        'state_name': state,
        'fld_state_id': stateId,
        'fld_dist_id': districtId,
        'fld_taluka_id': talukaId,
        'dist_name': district,
      },
    };
  }
}
