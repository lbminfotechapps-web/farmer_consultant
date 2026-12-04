class VisitReportEntity {
  final bool status;
  final String message;
  final List<VisitReportDataEntity> result;

  const VisitReportEntity({
    required this.status,
    required this.message,
    required this.result,
  });
}

class VisitReportDataEntity {
  final String id;
  final String adminName;
  final String mobileNo;
  final String visitCount;

  const VisitReportDataEntity({
    required this.id,
    required this.adminName,
    required this.mobileNo,
    required this.visitCount,
  });
}