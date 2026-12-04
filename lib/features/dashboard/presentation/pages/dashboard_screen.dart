import 'dart:async';

import 'package:farmer_consultant/core/di/crop_di.dart';
import 'package:farmer_consultant/core/notification/fcm_service.dart';
import 'package:farmer_consultant/core/secure_storage/secure_storage.dart';
import 'package:farmer_consultant/core/theme/app_dynamic_colors.dart';
import 'package:farmer_consultant/core/widgets/appbar.dart';
import 'package:farmer_consultant/core/router/app_router.dart';
import 'package:farmer_consultant/features/crop_schedule/presentation/bloc/crop_bloc.dart';
import 'package:farmer_consultant/features/crop_schedule/presentation/bloc/crop_event.dart';
import 'package:farmer_consultant/features/crop_schedule/presentation/bloc/crop_state.dart';
import 'package:farmer_consultant/features/dashboard/presentation/home_bloc/crop_schedule_bloc.dart';
import 'package:farmer_consultant/features/dashboard/presentation/home_bloc/crop_schedule_event.dart';
import 'package:farmer_consultant/features/dashboard/presentation/home_bloc/crop_schedule_state.dart';
import 'package:farmer_consultant/features/dashboard/presentation/widgets/dashboarrd_menu.dart';
import 'package:farmer_consultant/features/dashboard/presentation/widgets/farmer_banner.dart';
import 'package:farmer_consultant/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:farmer_consultant/features/notification/presentation/bloc/notification_event.dart';
import 'package:farmer_consultant/features/notification/presentation/bloc/notification_state.dart';
import 'package:farmer_consultant/features/weather/weather_card.dart';
import 'package:farmer_consultant/features/weather/weather_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:farmer_consultant/l10n/app_localizations.dart';

import '../widgets/dashboard_activity_card.dart';
import '../widgets/success_stories_card.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;
  final String location;
  final String? profileImage;
  final int notificationCount;

  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onCropCareTap;
  final VoidCallback? onDiseaseCheckTap;
  final VoidCallback? onWeatherTap;
  final VoidCallback? onMyFieldsTap;
  final VoidCallback? onCropScheduleTap;
  final VoidCallback? onAiDiagnosisTap;
  final VoidCallback? onSuccessStoriesTap;

  const DashboardScreen({
    super.key,
    this.userName = '',
    this.location = 'Nashik, Maharashtra',
    this.profileImage,
    this.notificationCount = 0,
    this.onProfileTap,
    this.onNotificationTap,
    this.onCropCareTap,
    this.onDiseaseCheckTap,
    this.onWeatherTap,
    this.onMyFieldsTap,
    this.onCropScheduleTap,
    this.onAiDiagnosisTap,
    this.onSuccessStoriesTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late int _notificationCount;
  StreamSubscription<void>? _notificationSubscription;
  bool _isLoggingOut = false;
  DateTime? _activeFrom;
  DateTime? _activeTo;
  final DateFormat _apiFormat = DateFormat('dd-MM-yyyy');
  bool _isOpeningNotifications = false;
  double? _currentTemperature;
  bool _loadingWeather = false;
  @override
  void initState() {
    super.initState();
    _notificationCount = widget.notificationCount;
    WidgetsBinding.instance.addObserver(this);
    _notificationSubscription = FcmService.notificationReceived.listen((_) {
      if (mounted) _loadNotifications();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadSchedules();
      _loadSpecialists();
      _loadNotifications();
      _loadWeather();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadNotifications();
  }

  Future<void> _openNotifications() async {
    if (_isOpeningNotifications) return;

    _isOpeningNotifications = true;

    try {
      final farmerId = (await SecureStorage.instance.getFarmerId()).trim();

      if (!mounted) return;

      if (farmerId.isEmpty) {
        _showMessage('Farmer ID not found. Please login again.');
        return;
      }

      context.read<CropScheduleBloc>().add(
        UpdateNotificationStatusEvent(farmerId: farmerId),
      );

      if (widget.onNotificationTap != null) {
        widget.onNotificationTap!();
      } else {
        await context.push(AppRouter.notification, extra: farmerId);
      }

      if (!mounted) return;

      await _loadNotifications();
    } catch (e) {
      debugPrint('Open Notifications Error: $e');
    } finally {
      _isOpeningNotifications = false;
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) {
      return;
    }
    setState(() => _isLoggingOut = true);
    try {
      final storage = sl<SecureStorage>();

      await storage.clearUserData();
      if (!mounted) return;
      context.go(AppRouter.login);
    } catch (_) {
      if (mounted) _showMessage(AppLocalizations.of(context)!.logoutError);
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  int _getScheduleCount(CropState state) {
    if (state.cropStatus != CropStatus.success) {
      return 0;
    }

    final today = DateTime.now();

    final fromDate =
        _activeFrom ?? DateTime(today.year, today.month, today.day);

    final toDate = _activeTo ?? fromDate;

    return state.sceduleentityList.where((schedule) {
      final date = DateFormat(
        'dd-MM-yyyy',
      ).tryParseStrict(schedule.scheduleDate.trim());

      if (date == null) return false;

      final scheduleDay = DateTime(date.year, date.month, date.day);
      final fromDay = DateTime(fromDate.year, fromDate.month, fromDate.day);
      final toDay = DateTime(toDate.year, toDate.month, toDate.day);

      return !scheduleDay.isBefore(fromDay) && !scheduleDay.isAfter(toDay);
    }).length;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refreshDashboard() async {
    try {
      await Future.wait([
        _loadSchedules(waitForResult: true),
        _loadSpecialists(),
        _loadNotifications(waitForResult: true),
        _loadWeather(),
      ]);
    } catch (_) {
      if (mounted) {
        _showMessage('Unable to refresh dashboard. Please try again.');
      }
    }
  }

  Future<void> _loadSpecialists() async {
    final farmerId = (await SecureStorage.instance.getFarmerId()).trim();
    if (!mounted || farmerId.isEmpty) return;
    context.read<CropScheduleBloc>().add(
      GetSpecialistListEvent(farmerId: farmerId),
    );
  }

  Future<void> _openSpecialistDialer(String number) async {
    final phone = number.trim();
    if (phone.isEmpty) return;
    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: phone));
      if (!opened && mounted) _showMessage('Unable to open the dialer.');
    } catch (_) {
      if (mounted) _showMessage('Unable to open the dialer.');
    }
  }

  Future<void> _loadWeather() async {
    if (_loadingWeather) return;
    _loadingWeather = true;
    try {
      final weather = await WeatherService().getWeather();
      if (mounted) {
        setState(() => _currentTemperature = weather.currentTemperature);
      }
    } catch (error) {
      debugPrint('Dashboard weather unavailable: $error');
    } finally {
      _loadingWeather = false;
    }
  }

  Future<void> _loadSchedules({bool waitForResult = false}) async {
    final String farmerId = await SecureStorage.instance.getFarmerId();

    if (!mounted) return;

    final today = DateTime.now();

    final fromDate = _activeFrom ?? today;
    final toDate = _activeTo ?? today;

    debugPrint('========== DASHBOARD SCHEDULE API ==========');
    debugPrint('farmerId: $farmerId');
    debugPrint('fromDate: ${_apiFormat.format(fromDate)}');
    debugPrint('toDate: ${_apiFormat.format(toDate)}');

    final bloc = context.read<CropBloc>();
    final completed = waitForResult
        ? bloc.stream
              .firstWhere(
                (state) =>
                    state.cropStatus == CropStatus.success ||
                    state.cropStatus == CropStatus.failure,
              )
              .timeout(const Duration(seconds: 30))
        : null;
    bloc.add(
      GetCropScheduleEvent(
        farmerId,
        // fromDate: _apiFormat.format(fromDate),
        // toDate: _apiFormat.format(toDate),
      ),
    );
    if (completed != null) await completed;
  }

  Future<void> _loadNotifications({bool waitForResult = false}) async {
    final farmerId = await SecureStorage.instance.getFarmerId();

    if (!mounted) return;

    final userId = int.tryParse(farmerId.trim());
    if (userId == null || userId <= 0) {
      debugPrint('Invalid farmer ID: $farmerId');
      return;
    }

    final bloc = context.read<NotificationBloc>();
    final completed = waitForResult
        ? bloc.stream
              .firstWhere(
                (state) =>
                    state is NotificationLoaded || state is NotificationError,
              )
              .timeout(const Duration(seconds: 30))
        : null;
    bloc.add(
      GetNotificationListEvent(
        userId: userId,
        isLogin: true,
        userType: '',
        loadAll: true,
      ),
    );
    if (completed != null) await completed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final strings = AppLocalizations.of(context)!;
    return BlocListener<NotificationBloc, NotificationState>(
      listener: (context, state) {
        if (state is NotificationLoaded) {
          setState(() {
            _notificationCount = state.notifications
                .where((notification) => notification.seenFlag == '0')
                .length;
          });
        }
      },
      child: Scaffold(
        backgroundColor: context.appBackground,
        appBar: CommonDashboardAppBar(
          // backgroundColor: colors.surface,
          userName: widget.userName,
          greeting: '${strings.welcome},',
          location: widget.location,
          profileImage: widget.profileImage,
          notificationCount: _notificationCount,
          onNotificationTap: _openNotifications,
          onProfileTap: () {
            context.push('/profile');
            // _logout();
          },
        ),

        // Existing bottom navigation is managed by parent.
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.farmAtAGlance,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat(
                          'dd MMM, yyyy',
                          strings.localeName,
                        ).format(DateTime.now()),
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const FarmingBanner(),
                  const SizedBox(height: 26),
                  BlocBuilder<CropScheduleBloc, CropScheduleState>(
                    buildWhen: (previous, current) =>
                        previous.specialistList != current.specialistList,
                    builder: (context, state) {
                      final response = state.specialistList;
                      if (response == null ||
                          !response.status ||
                          response.result.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Text(
                                strings.specialists,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurface,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 58,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: response.result.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final specialist = response.result[index];
                                return Container(
                                  width: 185,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: colors.outlineVariant.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: colors.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.person_outline_rounded,
                                          color: colors.onPrimaryContainer,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              specialist.adminName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                height: 1.2,
                                                fontWeight: FontWeight.w700,
                                                color: colors.onSurface,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            InkWell(
                                              onTap:
                                                  specialist.mobileNo
                                                      .trim()
                                                      .isEmpty
                                                  ? null
                                                  : () => _openSpecialistDialer(
                                                      specialist.mobileNo,
                                                    ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.phone_outlined,
                                                    size: 15,
                                                    color: colors.primary,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Expanded(
                                                    child: Text(
                                                      specialist.mobileNo,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: colors
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    },
                  ),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        strings.todaysActivities,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Crop Schedule
                  BlocBuilder<CropBloc, CropState>(
                    builder: (context, state) {
                      return DashboardActivityCard(
                        title: strings.cropSchedule,
                        subtitle: strings.viewTodaysTasks,
                        icon: Icons.calendar_month_rounded,
                        onTap:
                            widget.onCropScheduleTap ??
                            () async {
                              final String farmerId = await SecureStorage
                                  .instance
                                  .getFarmerId();
                              if (!context.mounted) return;
                              await context.push(
                                AppRouter.cropScheduleList,
                                extra: farmerId,
                              );
                              if (!mounted) return;
                              await _loadSchedules();

                              debugPrint('Farmer ID: $farmerId');
                            },
                        notificationCount:
                            state.cropStatus == CropStatus.success
                            ? _getScheduleCount(state)
                            : null,
                      );
                    },
                  ),

                  // const SizedBox(height: 5),
                  const SizedBox(height: 10),

                  // Notifications
                  DashboardActivityCard(
                    title: strings.notifications,
                    subtitle: _notificationCount == 0
                        ? strings.noNotificationsAvailable
                        : strings.totalNotificationCount(_notificationCount),
                    icon: Icons.notifications_rounded,

                    notificationCount: _notificationCount,
                    onTap: _openNotifications,
                  ),

                  const SizedBox(height: 26),
                  DashboardMenu(
                    currentTemperature: _currentTemperature,
                    onWeatherTap:
                        widget.onWeatherTap ??
                        () {
                          WeatherCardDialog.show(context);
                        },

                    onMyPlotsTap:
                        widget.onMyFieldsTap ??
                        () {
                          context.push(AppRouter.plotList);
                        },
                    plotmeasurementTap: () {
                      context.push(AppRouter.plotmeasurement);
                    },
                    onQuickReferenceTap: () {
                      context.push(AppRouter.quickReferance);
                    },

                    onNearDealersTap: () {
                      context.push('/nearealers');
                    },

                    onContactUsTap: () {
                      context.push('/contactUs');
                    },

                    onImportantLinksTap: () {
                      context.push(AppRouter.importantLink);
                    },

                    onSocialMediaTap: () {
                      context.push('/social');
                    },

                    onAboutUsTap: () {
                      context.push('/aboutUs');
                    },

                    onCropAdviceTap: () {
                      context.push(AppRouter.cropSchedule);
                    },

                    onGalleryTap: () {
                      context.push(AppRouter.gallery);
                    },
                  ),
                  const SizedBox(height: 24),
                  SuccessStoriesCard(
                    onTap: () async {
                      final String farmerId = await SecureStorage.instance
                          .getFarmerId();
                      context.push(
                        AppRouter.farmerSuccessStories,
                        extra: farmerId,
                      );
                    },
                    //  widget.onSuccessStoriesTap
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
