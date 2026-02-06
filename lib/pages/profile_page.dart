import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isEditing = false;
  bool isLoading = true;
  String driverId = '';

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final TextEditingController licenceController = TextEditingController();
  String selectedVehicleType = '';
  String selectedAvailableVehicle = '';
  List<String> availableVehicles = [];
  final TextEditingController vehicleNumberController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();
  final TextEditingController insuranceController = TextEditingController();
  final TextEditingController pollutionCertController = TextEditingController();
  final TextEditingController kaPermitController = TextEditingController();

  DateTime? insuranceExpiryDate;
  DateTime? licenseExpiryDate;
  DateTime? pollutionExpiryDate;
  DateTime? kaPermitExpiryDate;
  String deliveryType = 'Both Types';
  String vehicleCondition = 'Good';
  String status = 'Available';
  bool isActive = true;
  int totalDeliveries = 0;
  String? driverImageUrl;
  String? licenseImageUrl;
  String? idProofUrl;
  String? insuranceImageUrl;
  String? pollutionCertImageUrl;
  File? selectedImage;
  File? selectedLicenseImage;
  File? selectedIdProof;
  File? selectedInsuranceImage;
  File? selectedPollutionCertImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final info = await AuthService().getDriverInfo();
    driverId = info['id']!;
    final did = info['did']!;
    
    final result = await AuthService().getProfile(did);
    
    if (result['success'] && result['data'] != null) {
      final responseData = result['data'];
      final p = responseData['data'] ?? responseData;
      print('Profile data: $p');
      setState(() {
        nameController.text = p['driver_name'] ?? '';
        phoneController.text = p['phone_number'] ?? '';
        emailController.text = p['email'] ?? '';
        addressController.text = p['address'] ?? '';
        cityController.text = p['city'] ?? '';
        stateController.text = p['state'] ?? '';
        pinCodeController.text = p['pin_code'] ?? '';
        licenceController.text = p['license_number'] ?? '';
        final vType = (p['vehicle_type'] ?? '').toLowerCase();
        if (vType == 'r1' || vType == 'r1 vehicle') {
          selectedVehicleType = 'R1 vehicle';
        } else if (vType == 'rental' || vType == 'rental vehicle') {
          selectedVehicleType = 'Rental vehicle';
        } else if (vType == 'third party' || vType == 'third party vehicle') {
          selectedVehicleType = 'Third party vehicle';
        } else {
          selectedVehicleType = 'R1 vehicle';
        }
        
        selectedAvailableVehicle = p['available_vehicle'] ?? '';
        availableVehicles = [selectedAvailableVehicle];
        if (p['available_vehicles'] != null && p['available_vehicles'] is List) {
          availableVehicles = List<String>.from(p['available_vehicles']);
        }
        vehicleNumberController.text = p['vehicle_number'] ?? '';
        capacityController.text = p['capacity']?.toString() ?? '';
        insuranceController.text = p['insurance_number'] ?? '';
        pollutionCertController.text = p['pollution_certificate'] ?? '';
        kaPermitController.text = p['ka_permit'] ?? '';
        deliveryType = p['delivery_type'] ?? 'Both Types';
        vehicleCondition = p['vehicle_condition'] ?? 'Good';
        status = p['status'] ?? 'Available';
        isActive = p['is_active'] ?? true;
        totalDeliveries = p['total_deliveries'] ?? 0;
        driverImageUrl = p['driver_image'];
        licenseImageUrl = p['license_image'];
        idProofUrl = p['driver_id_proof'];
        insuranceImageUrl = p['insurance_image'];
        pollutionCertImageUrl = p['pollution_cert_image'];
        
        if (p['license_expiry_date'] != null) licenseExpiryDate = DateTime.parse(p['license_expiry_date']);
        if (p['insurance_expiry_date'] != null) insuranceExpiryDate = DateTime.parse(p['insurance_expiry_date']);
        if (p['pollution_certificate_expiry_date'] != null) pollutionExpiryDate = DateTime.parse(p['pollution_certificate_expiry_date']);
        if (p['ka_permit_expiry_date'] != null) kaPermitExpiryDate = DateTime.parse(p['ka_permit_expiry_date']);
        
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pinCodeController.dispose();
    licenceController.dispose();

    vehicleNumberController.dispose();
    capacityController.dispose();
    insuranceController.dispose();
    pollutionCertController.dispose();
    kaPermitController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      isEditing = !isEditing;
      if (!isEditing) {
        selectedImage = null; // Clear selected image when canceling
      }
    });
  }

  Future<void> _saveProfile() async {
    setState(() {
      isLoading = true;
      selectedImage = null; // Clear selected image before saving
    });
    
    final info = await AuthService().getDriverInfo();
    final did = info['did']!;
    
    final profileData = {
      'driver_name': nameController.text,
      'email': emailController.text,
      'phone_number': phoneController.text,
      'address': addressController.text,
      'city': cityController.text,
      'state': stateController.text,
      'pin_code': pinCodeController.text,
      'license_number': licenceController.text,
      'license_expiry_date': licenseExpiryDate?.toIso8601String().split('T')[0],
      'vehicle_type': selectedVehicleType,
      'available_vehicle': selectedAvailableVehicle,
      'vehicle_number': vehicleNumberController.text,
      'vehicle_condition': vehicleCondition,
      'capacity': capacityController.text,
      'insurance_number': insuranceController.text,
      'insurance_expiry_date': insuranceExpiryDate?.toIso8601String().split('T')[0],
      'pollution_certificate': pollutionCertController.text,
      'pollution_certificate_expiry_date': pollutionExpiryDate?.toIso8601String().split('T')[0],
      'ka_permit': kaPermitController.text,
      'ka_permit_expiry_date': kaPermitExpiryDate?.toIso8601String().split('T')[0],
      'delivery_type': deliveryType,
    };
    
    final result = await AuthService().updateProfile(did, profileData);
    
    setState(() {
      isLoading = false;
      isEditing = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] ? 'Profile updated successfully' : result['message']),
        backgroundColor: result['success'] ? const Color(0xFF00A86B) : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    
    if (result['success']) {
      await _loadProfile(); // Reload profile to get updated data from server
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });
        print('Image selected: ${image.path}');
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> _pickFile(String type) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      
      if (result != null) {
        setState(() {
          if (type == 'license') {
            selectedLicenseImage = File(result.files.single.path!);
          } else if (type == 'idproof') {
            selectedIdProof = File(result.files.single.path!);
          } else if (type == 'insurance') {
            selectedInsuranceImage = File(result.files.single.path!);
          } else if (type == 'pollution') {
            selectedPollutionCertImage = File(result.files.single.path!);
          }
        });
        print('$type file selected: ${result.files.single.path}');
      }
    } catch (e) {
      print('Error picking file: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: insuranceExpiryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00A86B),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != insuranceExpiryDate) {
      setState(() {
        insuranceExpiryDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00A86B)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D084), Color(0xFF00A86B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00A86B).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: isEditing ? _pickImage : null,
                  child: Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          image: selectedImage != null
                              ? DecorationImage(image: FileImage(selectedImage!), fit: BoxFit.cover)
                              : (driverImageUrl != null && driverImageUrl!.isNotEmpty
                                  ? DecorationImage(image: NetworkImage('http://192.168.29.140:8000$driverImageUrl'), fit: BoxFit.cover)
                                  : null),
                        ),
                        child: (selectedImage == null && (driverImageUrl == null || driverImageUrl!.isEmpty))
                            ? const Icon(Icons.person, size: 40, color: Color(0xFF00A86B))
                            : null,
                      ),
                      if (isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Color(0xFF00A86B), shape: BoxShape.circle),
                            child: Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nameController.text,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Driver ID: $driverId',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isActive ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(status, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                          Text('$totalDeliveries Deliveries', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _toggleEdit,
                  icon: Icon(
                    isEditing ? Icons.close : Icons.edit,
                    color: Colors.white,
                  ),
                  tooltip: isEditing ? 'Cancel' : 'Edit Profile',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Personal Information Section
          _buildSectionTitle('Personal Information'),
          const SizedBox(height: 12),
          _buildInfoCard([
            _buildInfoField('Driver Name', nameController, Icons.person_outline),
            _buildInfoField('Phone Number', phoneController, Icons.phone_outlined),
            _buildInfoField('Email', emailController, Icons.email_outlined, keyboardType: TextInputType.emailAddress),
            _buildInfoField('Address', addressController, Icons.location_on_outlined, maxLines: 2),
            _buildInfoField('City', cityController, Icons.location_city_outlined),
            _buildInfoField('State', stateController, Icons.map_outlined),
            _buildInfoField('Pin Code', pinCodeController, Icons.pin_drop_outlined),
          ]),
          const SizedBox(height: 20),

          // License Information Section
          _buildSectionTitle('License Information'),
          const SizedBox(height: 12),
          _buildInfoCard([
            _buildInfoField('License Number', licenceController, Icons.credit_card_outlined),
            _buildDateFieldCustom('License Expiry Date', licenseExpiryDate),
            _buildFileUploadField('License Image', licenseImageUrl, selectedLicenseImage, 'license'),
            _buildFileUploadField('ID Proof', idProofUrl, selectedIdProof, 'idproof'),
          ]),
          const SizedBox(height: 20),

          // Vehicle Information Section
          _buildSectionTitle('Vehicle Information'),
          const SizedBox(height: 12),
          _buildInfoCard([
            _buildDropdown('Vehicle Type', selectedVehicleType, ['R1 vehicle', 'Rental vehicle', 'Third party vehicle'], (v) => setState(() => selectedVehicleType = v!), Theme.of(context).brightness == Brightness.dark),
            _buildDropdown('Available Vehicle', selectedAvailableVehicle, availableVehicles.isEmpty ? ['No vehicles'] : availableVehicles, (v) => setState(() => selectedAvailableVehicle = v!), Theme.of(context).brightness == Brightness.dark),
            _buildInfoField('Vehicle Number', vehicleNumberController, Icons.pin_outlined),
            _buildInfoField('Capacity (kg)', capacityController, Icons.scale_outlined, keyboardType: TextInputType.number),
            _buildVehicleConditionField(),
          ]),
          const SizedBox(height: 20),

          // Insurance Information Section
          _buildSectionTitle('Insurance Information'),
          const SizedBox(height: 12),
          _buildInfoCard([
            _buildInfoField('Insurance Number', insuranceController, Icons.shield_outlined),
            _buildDateFieldCustom('Insurance Expiry Date', insuranceExpiryDate),
            _buildFileUploadField('Insurance Document', insuranceImageUrl, selectedInsuranceImage, 'insurance'),
          ]),
          const SizedBox(height: 20),

          // Permits & Certificates Section
          _buildSectionTitle('Permits & Certificates'),
          const SizedBox(height: 12),
          _buildInfoCard([
            _buildInfoField('Pollution Certificate', pollutionCertController, Icons.eco_outlined),
            _buildDateFieldCustom('Pollution Expiry Date', pollutionExpiryDate),
            _buildFileUploadField('Pollution Certificate Document', pollutionCertImageUrl, selectedPollutionCertImage, 'pollution'),
            _buildInfoField('KA Permit', kaPermitController, Icons.description_outlined),
            _buildDateFieldCustom('KA Permit Expiry Date', kaPermitExpiryDate),
          ]),
          const SizedBox(height: 20),

          // Delivery Type Section
          _buildSectionTitle('Service Type'),
          const SizedBox(height: 12),
          _buildDeliveryTypeCard(),
          const SizedBox(height: 24),

          // Save Button
          if (isEditing)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A86B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                child: const Text(
                  'Save Profile',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : const Color(0xFF2C3E50),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        );
      },
    );
  }

  Widget _buildInfoField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                enabled: isEditing,
                maxLines: maxLines,
                keyboardType: keyboardType,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDarkMode
                      ? Colors.white
                      : (isEditing ? Colors.black : Colors.grey[700]),
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    icon,
                    color: isEditing
                        ? const Color(0xFF00A86B)
                        : Colors.grey[400],
                    size: 20,
                  ),
                  filled: true,
                  fillColor: isDarkMode
                      ? (isEditing ? Colors.grey[800] : Colors.grey[850])
                      : (isEditing ? Colors.grey[50] : Colors.grey[100]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF00A86B),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateFieldCustom(String label, DateTime? date) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDarkMode ? Colors.white70 : Colors.grey[600])),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[850] : Colors.grey[100],
                  border: Border.all(color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: Colors.grey[400], size: 20),
                    const SizedBox(width: 16),
                    Text(
                      date != null ? '${date.day}/${date.month}/${date.year}' : 'Not set',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: isDarkMode ? Colors.white : Colors.grey[700]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryTypeCard() {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Delivery Type',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              _buildDeliveryOption('Local Pickups', 'Local Pickups'),
              _buildDeliveryOption('Line Airport', 'Line Airport'),
              _buildDeliveryOption('Both Types', 'Both Types'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDeliveryOption(String title, String value) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        final isSelected = deliveryType == value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: isEditing
                ? () {
                    setState(() {
                      deliveryType = value;
                    });
                  }
                : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF00A86B).withOpacity(0.1)
                    : (isDarkMode ? Colors.grey[850] : Colors.grey[50]),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF00A86B)
                      : (isDarkMode ? Colors.grey[700]! : Colors.grey[200]!),
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: isSelected
                        ? const Color(0xFF00A86B)
                        : Colors.grey[400],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF00A86B)
                            : (isDarkMode ? Colors.white70 : Colors.grey[700]),
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF00A86B),
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[600])),
          const SizedBox(height: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.grey[100],
              border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[200]!),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.arrow_drop_down_circle_outlined, color: Colors.grey[400], size: 20),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: items.contains(value) ? value : (items.isNotEmpty ? items[0] : null),
                      isExpanded: true,
                      dropdownColor: isDark ? Color(0xFF1E1E1E) : Colors.white,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black),
                      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: isEditing ? onChanged : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleConditionField() {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return _buildDropdown('Vehicle Condition', vehicleCondition, ['Excellent', 'Good', 'Average', 'Poor'], (v) => setState(() => vehicleCondition = v!), isDark);
    });
  }

  void _viewDocument(String? fileUrl, File? selectedFile, String title) {
    if (selectedFile != null || (fileUrl != null && fileUrl.isNotEmpty)) {
      final fileName = selectedFile?.path ?? fileUrl ?? '';
      final isPdf = fileName.toLowerCase().endsWith('.pdf');
      
      showDialog(
        context: context,
        builder: (context) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(title),
                backgroundColor: Color(0xFF00A86B),
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Container(
                constraints: BoxConstraints(maxHeight: 500, maxWidth: 400),
                padding: EdgeInsets.all(16),
                child: isPdf
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.picture_as_pdf, size: 80, color: Colors.red),
                          SizedBox(height: 16),
                          Text('PDF Document', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text(fileName.split('/').last, textAlign: TextAlign.center),
                          SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              // You can add PDF viewer here or external app launch
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('PDF viewing requires external app')),
                              );
                            },
                            icon: Icon(Icons.open_in_new),
                            label: Text('Open PDF'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00A86B),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      )
                    : selectedFile != null
                        ? Image.file(selectedFile, fit: BoxFit.contain)
                        : Image.network(
                            'http://192.168.29.140:8000$fileUrl',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.error, size: 60, color: Colors.red),
                                  SizedBox(height: 8),
                                  Text('Failed to load image'),
                                ],
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildFileUploadField(String label, String? fileUrl, File? selectedFile, String type) {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final hasFile = selectedFile != null || (fileUrl != null && fileUrl.isNotEmpty);
      final fileName = selectedFile != null ? selectedFile.path.split('/').last : (fileUrl != null ? fileUrl.split('/').last : 'No file');
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.grey[600])),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: isEditing ? () => _pickFile(type) : null,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[850] : Colors.grey[100],
                        border: Border.all(color: isDark ? Colors.grey[700]! : Colors.grey[200]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(hasFile ? Icons.check_circle : Icons.upload_file, color: hasFile ? Color(0xFF00A86B) : Colors.grey[400], size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              fileName,
                              style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isEditing) Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  ),
                ),
                if (hasFile) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _viewDocument(fileUrl, selectedFile, label),
                    icon: Icon(Icons.visibility, color: Color(0xFF00A86B)),
                    tooltip: 'View Image',
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    });
  }
}
