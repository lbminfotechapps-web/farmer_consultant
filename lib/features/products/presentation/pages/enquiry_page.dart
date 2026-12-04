import 'package:farmer_consultant/core/secure_storage/secure_storage.dart';
import 'package:farmer_consultant/core/theme/app_theme_context.dart';
import 'package:farmer_consultant/core/utility/custom_textformfield.dart';
import 'package:farmer_consultant/core/widgets/appbar.dart';
import 'package:farmer_consultant/features/products/presentation/bloc/product_bloc.dart';
import 'package:farmer_consultant/features/products/presentation/bloc/product_event.dart';
import 'package:farmer_consultant/features/products/presentation/bloc/product_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speech_to_text/speech_to_text.dart' as speech;

class EnquiryPage extends StatefulWidget {
  final String productId;
  final String productName;

  const EnquiryPage({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  State<EnquiryPage> createState() => _EnquiryPageState();
}

class _EnquiryPageState extends State<EnquiryPage> {
  final _formKey = GlobalKey<FormState>();

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _mobileController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _villageController = TextEditingController();

  final TextEditingController _addressController = TextEditingController();

  final TextEditingController _messageController = TextEditingController();
  final _speech = speech.SpeechToText();
  bool _listening = false;
  bool _startingSpeech = false;

  // ============================================================
  // SELECTED VALUES
  // ============================================================

  String? selectedStateId;
  String? selectedDistrictId;
  String? selectedTalukaId;

  String userId = '';
  final _stateController = TextEditingController();
  final _districtController = TextEditingController();
  final _talukaController = TextEditingController();
  bool _locationLoaded = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _messageController.text = 'I would like to buy this product.';
    debugPrint('======================================');
    debugPrint('PRODUCT ENQUIRY PAGE');
    debugPrint('PRODUCT ID   : ${widget.productId}');
    debugPrint('PRODUCT NAME : ${widget.productName}');
    debugPrint('======================================');

    _loadUser();
  }

  // ============================================================
  // LOAD USER
  // ============================================================

  Future<void> _loadUser() async {
    try {
      final data = await SecureStorage.instance.getUserData();
      if (!mounted) return;
      setState(() {
        userId = data?['fld_farmer_id']?.toString() ?? '';
        selectedStateId = data?['fld_state_id']?.toString().trim();
        selectedDistrictId = data?['fld_dist_id']?.toString().trim();
        selectedTalukaId = data?['fld_taluka_id']?.toString().trim();
        _stateController.text = data?['state_name']?.toString() ?? '';
        _districtController.text = data?['dist_name']?.toString() ?? '';
        _talukaController.text = data?['taluka_name']?.toString() ?? '';
        _locationLoaded = true;
      });
    } catch (e, stackTrace) {
      debugPrint('LOAD USER ERROR = $e');

      debugPrint('$stackTrace');

      if (mounted) {
        _showMessage('Unable to load user information', isError: true);
      }
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _speech.cancel();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _villageController.dispose();
    _addressController.dispose();
    _messageController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _talukaController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductBloc, ProductState>(
      listenWhen: (previous, current) {
        // Listen ONLY when submit status changes.
        return previous.submitStatus != current.submitStatus;
      },
      listener: (context, state) {
        // ------------------------------------------------------
        // SUBMIT SUCCESS
        // ------------------------------------------------------

        if (state.submitStatus == SubmitEnquiryStatus.success) {
          _showSuccessDialog(
            state.message.isNotEmpty
                ? state.message
                : 'Enquiry submitted successfully.',
          );
          return;
        }

        // ------------------------------------------------------
        // SUBMIT ERROR
        // ------------------------------------------------------

        if (state.submitStatus == SubmitEnquiryStatus.error) {
          _showErrorSnackBar(
            state.message.isNotEmpty ? state.message : 'Something went wrong.',
          );
          return;
        }
      },
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductCard(),

                  const SizedBox(height: 20),

                  _buildSectionTitle(
                    icon: Icons.person_outline_rounded,
                    title: 'Contact Details',
                    subtitle: 'Enter your basic contact information',
                  ),

                  const SizedBox(height: 14),

                  _buildContactFields(),

                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    icon: Icons.location_on_outlined,
                    title: 'Location Details',
                    subtitle: 'Select your location',
                  ),

                  const SizedBox(height: 14),

                  _buildLocationFields(),

                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    icon: Icons.description_outlined,
                    title: 'Enquiry Details',
                    subtitle: 'Tell us what you would like to know',
                  ),

                  const SizedBox(height: 14),

                  _buildEnquiryFields(),

                  const SizedBox(height: 28),

                  _buildSubmitButton(),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // APP BAR
  // ============================================================

  PreferredSizeWidget _buildAppBar() {
    return CommonDashboardAppBar(
      title: 'Product Enquiry',
      showProfile: false,
      showNotification: false,
      onBackTap: () => Navigator.pop(context),
    );
  }

  // ============================================================
  // PRODUCT CARD
  // ============================================================

  Widget _buildProductCard() {
    final productName = widget.productName.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.primaryColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: context.cardBackgroundColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: context.appColors.shadow.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: context.primaryColor,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Product',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.onPrimaryColor.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  productName.isNotEmpty ? productName : 'Product Enquiry',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    color: context.onPrimaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: context.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'ENQUIRY',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: context.primaryColor,
                letterSpacing: .5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: context.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: context.primaryColor, size: 21),
        ),

        const SizedBox(width: 11),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.primaryTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CONTACT FIELDS
  // ============================================================

  Widget _buildContactFields() {
    return Column(
      children: [
        CustomTextFormField(
          controller: _nameController,
          hintText: 'Enter your name',
          labelText: 'Name *',
          prefixIcon: Icons.person_outline_rounded,
          suffixIcon: null,
          keyboardType: TextInputType.name,
          validator: _validateName,
        ),

        const SizedBox(height: 14),

        CustomTextFormField(
          controller: _mobileController,
          hintText: 'Enter 10 digit mobile number',
          labelText: 'Mobile Number *',
          prefixIcon: Icons.phone_outlined,
          suffixIcon: null,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          validator: _validateMobile,
          onChanged: (value) {
            if (value.length > 10) {
              _mobileController.text = value.substring(0, 10);

              _mobileController.selection = TextSelection.fromPosition(
                TextPosition(offset: _mobileController.text.length),
              );
            }
          },
        ),

        const SizedBox(height: 14),

        CustomTextFormField(
          controller: _emailController,
          hintText: 'Enter email address',
          labelText: 'Email',
          prefixIcon: Icons.email_outlined,
          suffixIcon: null,
          keyboardType: TextInputType.emailAddress,
          validator: _validateEmail,
        ),
      ],
    );
  }

  // ============================================================
  // LOCATION FIELDS
  // ============================================================

  Widget _buildLocationFields() {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        return Column(
          children: [
            CustomTextFormField(
              controller: _stateController,
              hintText: 'State unavailable',
              labelText: 'State',
              prefixIcon: Icons.map_outlined,
              suffixIcon: null,
              readOnly: true,
            ),

            const SizedBox(height: 14),

            CustomTextFormField(
              controller: _districtController,
              hintText: 'District unavailable',
              labelText: 'District',
              prefixIcon: Icons.location_city_outlined,
              suffixIcon: null,
              readOnly: true,
            ),

            const SizedBox(height: 14),

            CustomTextFormField(
              controller: _talukaController,
              hintText: 'Taluka unavailable',
              labelText: 'Taluka',
              prefixIcon: Icons.account_balance_outlined,
              suffixIcon: null,
              readOnly: true,
            ),

            const SizedBox(height: 14),

            CustomTextFormField(
              controller: _villageController,
              hintText: 'Enter village name',
              labelText: 'Village *',
              prefixIcon: Icons.holiday_village_outlined,
              suffixIcon: null,
              keyboardType: TextInputType.text,
              validator: _validateVillage,
            ),

            const SizedBox(height: 14),

            CustomTextFormField(
              controller: _addressController,
              hintText: 'Enter complete address',
              labelText: 'Address *',
              prefixIcon: Icons.location_on_outlined,
              suffixIcon: null,
              keyboardType: TextInputType.streetAddress,
              maxLines: 3,
              validator: _validateAddress,
            ),
          ],
        );
      },
    );
  }

  // // ============================================================
  // // ENQUIRY FIELDS
  // // ============================================================

  // Widget _buildEnquiryFields() {
  //   return CustomTextFormField(
  //     controller:
  //         _messageController,
  //     hintText:
  //         'Write your enquiry here...',
  //     labelText:
  //         'Message / Remark *',
  //     prefixIcon:
  //         Icons.chat_bubble_outline_rounded,
  //     suffixIcon: null,
  //     keyboardType:
  //         TextInputType.multiline,
  //     maxLines: 5,
  //     maxLength: 500,
  //     validator:
  //         _validateMessage,
  //   );
  // }

  // ============================================================
  // ENQUIRY FIELDS
  // ============================================================

  Widget _buildEnquiryFields() {
    return CustomTextFormField(
      controller: _messageController,
      hintText: 'Write your enquiry here...',
      labelText: 'Message / Remark *',
      prefixIcon: Icons.chat_bubble_outline_rounded,
      suffixIcon: _listening
          ? Icons.stop_circle_outlined
          : Icons.mic_none_rounded,
      onSuffixIconTap: _startingSpeech ? null : _toggleSpeech,
      keyboardType: TextInputType.multiline,
      maxLines: 5,
      maxLength: 500,
      validator: _validateMessage,
    );
  }

  Future<void> _toggleSpeech() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _startingSpeech = true);
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!mounted) return;
      if (!available) {
        final message = switch (Localizations.localeOf(context).languageCode) {
          'hi' => 'वॉइस इनपुट उपलब्ध नहीं है। माइक्रोफ़ोन की अनुमति जांचें।',
          'mr' => 'व्हॉइस इनपुट उपलब्ध नाही. मायक्रोफोनची परवानगी तपासा.',
          _ => 'Voice input is unavailable. Check microphone permission.',
        };
        _showMessage(message, isError: true);
        return;
      }
      final existing = _messageController.text.trim();
      final prefix = existing.isEmpty ? '' : '$existing ';
      final language = Localizations.localeOf(
        context,
      ).languageCode.toLowerCase();
      final locales = await _speech.locales();
      if (!mounted) return;
      final matches = locales.where((locale) {
        final id = locale.localeId.toLowerCase();
        return id == language ||
            id.startsWith('${language}_') ||
            id.startsWith('$language-');
      });
      setState(() => _listening = true);
      await _speech.listen(
        localeId: matches.isEmpty ? null : matches.first.localeId,
        listenOptions: speech.SpeechListenOptions(
          pauseFor: const Duration(seconds: 3),
          listenFor: const Duration(seconds: 60),
        ),
        onResult: (result) {
          if (!mounted) return;
          final text = '$prefix${result.recognizedWords}'.characters
              .take(500)
              .toString();
          _messageController.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          );
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        _showMessage(
          'Voice input is unavailable. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _startingSpeech = false);
    }
  }

  // ============================================================
  // SUBMIT BUTTON
  // ============================================================

  Widget _buildSubmitButton() {
    return BlocBuilder<ProductBloc, ProductState>(
      buildWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      builder: (context, state) {
        final bool isLoading =
            state.submitStatus == SubmitEnquiryStatus.loading;

        return SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: isLoading ? null : _submitEnquiry,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.primaryColor,
              foregroundColor: context.onPrimaryColor,
              disabledBackgroundColor: context.primaryColor.withValues(
                alpha: .55,
              ),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isLoading
                  ? SizedBox(
                      key: ValueKey('loading'),
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          context.onPrimaryColor,
                        ),
                      ),
                    )
                  : const Row(
                      key: ValueKey('submit'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded, size: 20),
                        SizedBox(width: 9),
                        Text(
                          'Submit Enquiry',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // SUBMIT ENQUIRY
  // ============================================================

  void _submitEnquiry() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ----------------------------------------------------------
    // USER ID
    // ----------------------------------------------------------

    // if (userId.trim().isEmpty) {
    //   _showErrorSnackBar(
    //     'User ID not found. Please login again.',
    //   );
    //   return;
    // }

    if (!_locationLoaded ||
        [
          selectedStateId,
          selectedDistrictId,
          selectedTalukaId,
        ].any((id) => id == null || id.isEmpty || id == '0')) {
      _showErrorSnackBar('Location details are missing. Please log in again.');
      return;
    }
    // ----------------------------------------------------------
    // PRODUCT
    // ----------------------------------------------------------

    final String productName = widget.productName.trim();

    if (productName.isEmpty) {
      _showErrorSnackBar('Product name is missing.');
      return;
    }

    // ==========================================================
    // PARAMETERS
    // ==========================================================

    final Map<String, String> params = {
      'farmerId': userId.trim(),

      'productId': widget.productId.trim(),

      'product_name': productName,

      'name': _nameController.text.trim(),

      'mobileNo': _mobileController.text.trim(),

      'email': _emailController.text.trim(),

      'stateId': selectedStateId!.trim(),

      'districtId': selectedDistrictId!.trim(),

      'talukaId': selectedTalukaId!.trim(),

      'village': _villageController.text.trim(),

      'city': _villageController.text.trim(),

      'address': _addressController.text.trim(),

      'message': _messageController.text.trim(),
    };

    // ==========================================================
    // DEBUG
    // ==========================================================

    debugPrint('======================================');

    debugPrint('SUBMIT ENQUIRY');

    debugPrint('USER ID      : $userId');

    debugPrint('PRODUCT ID   : ${widget.productId}');

    debugPrint('PRODUCT NAME : $productName');

    debugPrint('STATE ID     : $selectedStateId');

    debugPrint('DISTRICT ID  : $selectedDistrictId');

    debugPrint('TALUKA ID    : $selectedTalukaId');

    debugPrint('REQUEST DATA : $params');

    debugPrint('======================================');

    // ==========================================================
    // SEND
    // ==========================================================

    context.read<ProductBloc>().add(SubmitEnquiryEvent(params: params));
  }

  // ============================================================
  // VALIDATORS
  // ============================================================

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter your name';
    }

    return null;
  }

  String? _validateMobile(String? value) {
    final mobile = value?.trim() ?? '';

    if (mobile.isEmpty) {
      return 'Please enter mobile number';
    }

    if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
      return 'Mobile number must be 10 digits';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return null;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  String? _validateVillage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter village';
    }

    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter address';
    }

    return null;
  }

  String? _validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your enquiry';
    }

    return null;
  }

  // ============================================================
  // SUCCESS DIALOG
  // ============================================================

  Future<void> _showSuccessDialog(String message) async {
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: dialogContext.cardBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 68,
                width: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dialogContext.primaryColor.withValues(alpha: 0.08),
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: dialogContext.primaryColor,
                  size: 38,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Enquiry Submitted',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: dialogContext.primaryTextColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: dialogContext.secondaryTextColor,
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dialogContext.primaryColor,
                    foregroundColor: dialogContext.onPrimaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (mounted && navigator.mounted) navigator.pop();
  }

  // ============================================================
  // ERROR SNACKBAR
  // ============================================================

  void _showErrorSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          backgroundColor: context.appColors.error,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: context.appColors.onError,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: context.appColors.onError,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError
            ? context.appColors.error
            : context.primaryColor,
        content: Text(
          message,
          style: TextStyle(
            color: isError ? context.appColors.onError : context.onPrimaryColor,
          ),
        ),
      ),
    );
  }
}
