import 'package:farmer_consultant/features/dashboard/doman/home_entity/visit_report_entity.dart';

class VisitReportModel extends VisitReportEntity {
  const VisitReportModel({
    required super.status,
    required super.message,
    required super.result,
  });

  factory VisitReportModel.fromJson(Map<String, dynamic> json) {
    return VisitReportModel(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      result: (json['result'] as List<dynamic>? ?? [])
          .map((e) => VisitReportDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class VisitReportDataModel extends VisitReportDataEntity {
  const VisitReportDataModel({
    required super.id,
    required super.adminName,
    required super.mobileNo,
    required super.visitCount,
  });

  factory VisitReportDataModel.fromJson(Map<String, dynamic> json) {
    return VisitReportDataModel(
      id: json['fld_id']?.toString() ?? '',
      adminName: json['fld_adm_name']?.toString() ?? '',
      mobileNo: json['fld_mobile_no']?.toString() ?? '',
      visitCount: json['visit_cnt']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fld_id': id,
      'fld_adm_name': adminName,
      'fld_mobile_no': mobileNo,
      'visit_cnt': visitCount,
    };
  }
}
