class ApiClient {
  static const String baseUrl =
      "http://192.168.1.253:85/solufine_agritech/mobileapi/Mobile_app_for_businessplus_kotlin_new";
  // "https://agroaicrm.com/solufine_agritech/mobileapi/Mobile_app_for_businessplus_kotlin_new";

  static const String imageBaseUrl =
      "https://agroaicrm.com/solufine_agritech/uploads/";

  static const String imageGalleryUrl =
      "https://agroaicrm.com/solufine_agritech/uploads/gallery/";

  static const String getBanner = '/get_banner';
  static const String getOtp = "/getOtp";
  static const String farmerLogin = "/farmerLogin";
  static const String getFarmerScheduleList = "/getFarmerScheduleList";
  static const String getCategoryproductDetails =
      "/get_category_product_details";

  static const String getProductName = "/get_product_name";

  static const String getFarmerWisePlots = "/getFarmerWisePlots";
  static const String getPlotwiseScheduleList = "/getPlotwiseScheduleList";

  static const String updateSchedule = "/updateSchedule";
  static const String getGalleryDetails = "/getGalleryDetails";

  static const String getFarmerNotificationList = "/getFarmerNotificationList";

  static const String getCropsSchedule = '/getCropsSchedule';
  static const String imageCropscheduleUrl =
      "https://agroaicrm.com/solufine_agritech/uploads/crop_schedule/";

  static const String organizationDetails = "/getOrganizationDetails";
  static const String getSocialMedia = "/getSocialMedia";
  static const String getImportantLinks = "/get_important_link";

  static const String nearByFarmerOutlet = "/nearByFarmerOutlet";
  static const String getFarmerScheduleDateList = "/getFarmerScheduleDateList";

  static const String addPlotFinance = "/add_plot_finance";
  static const String getPlotFinanceList = "/get_plot_finance_list";

  static const String deleteplotfinance = "/deleteplotfinance";
  static const String getSuccessStoriesList = "/getSuccessStoriesList";

  static const String updateNotificationStatus = "/updateNotificationStatus";
  static const String addScreenshot = "/add_screenshot";
  static const String getState = "/get_state";
  static const String getDistrictTaluka = '/get_district_taluka';

  static const String submitEnquiryDetails = '/submit_enquiry_details';
  static const String getSpecialistList = "/getSpecialistList";
}
