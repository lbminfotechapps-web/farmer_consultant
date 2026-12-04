import 'package:equatable/equatable.dart';
import 'package:farmer_consultant/features/dashboard/doman/home_entity/crop_schedule.dart';
import 'package:farmer_consultant/features/dashboard/doman/home_entity/success_story_entity.dart';
import 'package:farmer_consultant/features/dashboard/doman/home_entity/visit_report_entity.dart';

enum CropScheduleStatus { initial, loading, success, failure }

class CropScheduleState extends Equatable {
  final CropScheduleStatus status;
  final List<CropSchedule> schedules;
  final SuccessStoryEntity? successStoryEntity;
  final VisitReportEntity? specialistList;
  final String? errorMessage;

  const CropScheduleState({
    this.status = CropScheduleStatus.initial,
    this.schedules = const [],
    this.errorMessage,
    this.successStoryEntity,
    this.specialistList,
  });

  CropScheduleState copyWith({
    CropScheduleStatus? status,
    List<CropSchedule>? schedules,
    String? errorMessage,
    SuccessStoryEntity? successStoryEntity,
    bool clearErrorMessage = false,
    VisitReportEntity? specialistList,
  }) {
    return CropScheduleState(
      status: status ?? this.status,
      schedules: schedules ?? this.schedules,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      successStoryEntity: successStoryEntity ?? this.successStoryEntity,
      specialistList: specialistList ?? this.specialistList,
    );
  }

  @override
  List<Object?> get props => [
    status,
    schedules,
    errorMessage,
    successStoryEntity,
    specialistList,
  ];
}
