class LoginEntity {
  final bool status;
  final String message;
  final String farmerId;
  final String farmerName;
  final String mobileNo;
  final String address;
  final String taluka;
  final String state;
  final String stateId;
  final String districtId;
  final String talukaId;
  final String district;

  const LoginEntity({
    required this.status,
    required this.message,
    required this.farmerId,
    required this.farmerName,
    required this.mobileNo,
    required this.address,
    required this.taluka,
    required this.state,
    this.stateId = '',
    this.districtId = '',
    this.talukaId = '',
    this.district = '',
  });

  // Parse complete login API response
  factory LoginEntity.fromJson(Map<String, dynamic> json) {
    final result = json['result'] is Map
        ? Map<String, dynamic>.from(json['result'])
        : <String, dynamic>{};

    return LoginEntity(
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

  // Convert entity to JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'result': {
        'fld_farmer_id': farmerId,
        'fld_farmer_name': farmerName,
        'fld_mobile_no': mobileNo,
        'fld_address': address,
        'taluka_name':taluka,
        'state_name':state,
        'fld_state_id': stateId,
        'fld_dist_id': districtId,
        'fld_taluka_id': talukaId,
        'dist_name': district,
      },
    };
  }

  // Optional: create updated copy
  LoginEntity copyWith({
    bool? status,
    String? message,
    String? farmerId,
    String? farmerName,
    String? mobileNo,
    String? address,
    String? taluka,
     String? state,
    String? stateId,
    String? districtId,
    String? talukaId,
    String? district,
  }) {
    return LoginEntity(
      status: status ?? this.status,
      message: message ?? this.message,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      mobileNo: mobileNo ?? this.mobileNo,
      address: address ?? this.address,
      taluka: taluka??this.taluka,
      state: state??this.state,
      stateId: stateId ?? this.stateId,
      districtId: districtId ?? this.districtId,
      talukaId: talukaId ?? this.talukaId,
      district: district ?? this.district,
    );
  }
}
