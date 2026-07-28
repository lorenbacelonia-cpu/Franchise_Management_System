import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FareMatrixItem {
  TextEditingController destinationController = TextEditingController();
  TextEditingController regularFareController = TextEditingController();
  TextEditingController discountedFareController = TextEditingController();

  FareMatrixItem({String destination = '', String regular = '', String discounted = ''}) {
    destinationController.text = destination;
    regularFareController.text = regular;
    discountedFareController.text = discounted;
  }

  void dispose() {
    destinationController.dispose();
    regularFareController.dispose();
    discountedFareController.dispose();
  }
}

class RegisterTricycleFranchisePage extends StatefulWidget {
  const RegisterTricycleFranchisePage({super.key});

  @override
  State<RegisterTricycleFranchisePage> createState() => _RegisterTricycleFranchisePageState();
}

class _RegisterTricycleFranchisePageState extends State<RegisterTricycleFranchisePage> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Controllers para sa Operator
  final TextEditingController _operatorLastNameController = TextEditingController();
  final TextEditingController _operatorFirstNameController = TextEditingController();
  final TextEditingController _operatorMiddleNameController = TextEditingController();
  final TextEditingController _resAddressController = TextEditingController();
  final TextEditingController _telNoController = TextEditingController();

  // Controllers para sa Franchise & Vehicle Details
  final TextEditingController _applicationNoController = TextEditingController();
  final TextEditingController _paradaRouteController = TextEditingController();
  final TextEditingController _expirationDateController = TextEditingController();
  final TextEditingController _driverAvailabilityController = TextEditingController();
  final TextEditingController _plateNumberController = TextEditingController();
  final TextEditingController _cityPlateNoController = TextEditingController();

  // Controllers para sa Driver
  final TextEditingController _driverLastNameController = TextEditingController();
  final TextEditingController _driverFirstNameController = TextEditingController();
  final TextEditingController _driverMiddlenameController = TextEditingController();
  final TextEditingController _driverAddressController = TextEditingController();

  // Controllers para sa Beneficiary
  final TextEditingController _beneficiaryNameController = TextEditingController();
  final TextEditingController _beneficiaryAddressController = TextEditingController();

  // Dynamic Fare Matrix List
  final List<FareMatrixItem> _fareList = [
    FareMatrixItem(destination: 'Poblacion to Sua-Igot', regular: '55', discounted: '44'),
    FareMatrixItem(destination: 'Poblacion to Mrs. Peña', regular: '50', discounted: '40'),
    FareMatrixItem(destination: 'Bantayan to Sua-Igot', regular: '35', discounted: '28'),
    FareMatrixItem(destination: 'Bantayan to Mrs. Peña', regular: '30', discounted: '24'),
  ];

  // Dropdown / Selection Values
  String? _selectedStatus;
  String? _touristGuide = 'No';
  bool _isSubmitting = false;

  final List<String> _statusOptions = ['Active', 'Pending', 'Inactive', 'Suspended'];

  @override
  void dispose() {
    _operatorLastNameController.dispose();
    _operatorFirstNameController.dispose();
    _operatorMiddleNameController.dispose();
    _resAddressController.dispose();
    _telNoController.dispose();
    _applicationNoController.dispose();
    _paradaRouteController.dispose();
    _expirationDateController.dispose();
    _driverAvailabilityController.dispose();
    _plateNumberController.dispose();
    _cityPlateNoController.dispose();
    _driverLastNameController.dispose();
    _driverFirstNameController.dispose();
    _driverMiddlenameController.dispose();
    _driverAddressController.dispose();
    _beneficiaryNameController.dispose();
    _beneficiaryAddressController.dispose();
    for (var item in _fareList) {
      item.dispose();
    }
    super.dispose();
  }

  // Function para magdagdag ng panibagong Fare Row
  void _addFareRow() {
    setState(() {
      _fareList.add(FareMatrixItem());
    });
  }

  // Function para mag-delete ng Fare Row
  void _removeFareRow(int index) {
    if (_fareList.length > 1) {
      setState(() {
        _fareList[index].dispose();
        _fareList.removeAt(index);
      });
    }
  }

  // Date Picker para sa Expiration Date
  Future<void> _selectExpirationDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _expirationDateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final operatorFullName = '${_operatorFirstNameController.text.trim()} ${_operatorMiddleNameController.text.trim()} ${_operatorLastNameController.text.trim()}'.replaceAll(RegExp(r'\s+'), ' ').trim();
      final driverFullName = '${_driverFirstNameController.text.trim()} ${_driverMiddlenameController.text.trim()} ${_driverLastNameController.text.trim()}'.replaceAll(RegExp(r'\s+'), ' ').trim();

      final expDateText = _expirationDateController.text.trim();

      // I-format ang Fare List papuntang malinis na JSON / Text Format
      final List<Map<String, String>> fareData = _fareList.map((item) {
        return {
          'destination': item.destinationController.text.trim(),
          'regular': item.regularFareController.text.trim(),
          'discounted': item.discountedFareController.text.trim(),
        };
      }).toList();

      final String fareJsonString = jsonEncode(fareData);

      await _supabase.from('franchises').insert({
        'type': 'Tricycle',
        'operator_name': operatorFullName.isNotEmpty ? operatorFullName : null,
        'operator_last_name': _operatorLastNameController.text.trim(),
        'operator_first_name': _operatorFirstNameController.text.trim(),
        'operator_middle': _operatorMiddleNameController.text.trim(),
        'residential_address': _resAddressController.text.trim(),
        'tel_no': _telNoController.text.trim(),
        'application_no': _applicationNoController.text.trim(),
        'parada_route': _paradaRouteController.text.trim(),
        'status': _selectedStatus ?? 'Pending',
        'expiration_date': expDateText.isNotEmpty ? expDateText : null,
        'driver_availability': _driverAvailabilityController.text.trim(),
        'fare': fareJsonString, // Na-i-save bilang JSON String sa 'fare' text column
        'tourist_guide': _touristGuide ?? 'No',
        'driver_name': driverFullName.isNotEmpty ? driverFullName : null,
        'driver_address': _driverAddressController.text.trim(),
        'plate_number': _plateNumberController.text.trim(),
        'city_plate_no': _cityPlateNoController.text.trim(),
        'beneficiary_name': _beneficiaryNameController.text.trim(),
        'beneficiary_address': _beneficiaryAddressController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tricycle Franchise registered successfully!'), backgroundColor: Color(0xFF00B074)),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error registering franchise: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                children: [
                  // ================= HEADER CARD =================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4F4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCDCDC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back, size: 18, color: Colors.black87),
                              SizedBox(width: 8),
                              Text(
                                'Back to Dashboard',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black38),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.person_add_outlined, size: 22, color: Colors.black87),
                            ),
                            const SizedBox(width: 14),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Register Franchise',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                Text(
                                  'Add new franchise to the system',
                                  style: TextStyle(fontSize: 12, color: Colors.black54, fontStyle: FontStyle.italic),
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ================= FORM CONTAINER =================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4F4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCDCDC)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tricycle Registration Form',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const Text(
                            'Enter franchise details for registration',
                            style: TextStyle(fontSize: 12, color: Colors.black54, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 28),

                          // ================= MAIN 2-COLUMN LAYOUT =================
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // LEFT COLUMN
                              Expanded(
                                flex: 9,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildTripleInputGroup(
                                      label: 'Operator',
                                      controller1: _operatorLastNameController,
                                      hint1: '{Last Name}',
                                      controller2: _operatorFirstNameController,
                                      hint2: '{First Name}',
                                      controller3: _operatorMiddleNameController,
                                      hint3: '{Middle Name}',
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 6,
                                          child: _buildInputField(label: 'Residential Address', controller: _resAddressController),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          flex: 4,
                                          child: _buildInputField(label: 'Tel.no.', controller: _telNoController),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildDateField(
                                            label: 'Expiration Date',
                                            controller: _expirationDateController,
                                            onTap: () => _selectExpirationDate(context),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildInputField(label: 'Driver Availability', controller: _driverAvailabilityController),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    _buildTripleInputGroup(
                                      label: 'Driver',
                                      controller1: _driverLastNameController,
                                      hint1: '{Last Name}',
                                      controller2: _driverFirstNameController,
                                      hint2: '{First Name}',
                                      controller3: _driverMiddlenameController,
                                      hint3: '{Middlename}',
                                    ),
                                    const SizedBox(height: 18),
                                    _buildInputField(label: 'Address', controller: _driverAddressController),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 32),

                              // RIGHT COLUMN
                              Expanded(
                                flex: 11,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInputField(label: 'Application No.', controller: _applicationNoController),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildInputField(label: 'Parada/Route', controller: _paradaRouteController),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildDropdownField(
                                            label: 'Status',
                                            value: _selectedStatus,
                                            items: _statusOptions,
                                            hint: '<select>',
                                            onChanged: (val) => setState(() => _selectedStatus = val),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildReadOnlyField(label: 'Vehicle Type', value: 'Tricycle'),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildDropdownField(
                                            label: 'Tourist Guide',
                                            value: _touristGuide,
                                            items: const ['Yes', 'No'],
                                            hint: 'Yes/No',
                                            onChanged: (val) => setState(() => _touristGuide = val),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInputField(label: 'Plate Number', controller: _plateNumberController),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildInputField(label: 'City Plate No.', controller: _cityPlateNoController),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInputField(label: 'Beneficiary Name', controller: _beneficiaryNameController),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildInputField(label: 'Address', controller: _beneficiaryAddressController),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // ================= DYNAMIC FARE MATRIX SECTION =================
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBEBEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCCCCCC)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Fare Adjustment Matrix (per Destination)',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                                    ),
                                    TextButton.icon(
                                      onPressed: _addFareRow,
                                      icon: const Icon(Icons.add_circle, size: 18, color: Color(0xFF00B074)),
                                      label: const Text('Add Route / Zone', style: TextStyle(color: Color(0xFF00B074), fontWeight: FontWeight.bold, fontSize: 12)),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 10),
                                
                                // TABLE HEADER
                                const Row(
                                  children: [
                                    Expanded(flex: 5, child: Text('Destination', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                    SizedBox(width: 8),
                                    Expanded(flex: 3, child: Text('Regular Fare (₱)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                    SizedBox(width: 8),
                                    Expanded(flex: 3, child: Text('Student/Senior/PWD (₱)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                                    SizedBox(width: 30), // Para sa delete icon alignment
                                  ],
                                ),
                                const Divider(),

                                // FARE ROWS LIST
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: _fareList.length,
                                  itemBuilder: (context, index) {
                                    final item = _fareList[index];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 5,
                                            child: _buildMiniTextField(controller: item.destinationController, hint: 'e.g. Poblacion to Sua-Igot'),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            flex: 3,
                                            child: _buildMiniTextField(controller: item.regularFareController, hint: '55', isNumber: true),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            flex: 3,
                                            child: _buildMiniTextField(controller: item.discountedFareController, hint: '44', isNumber: true),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
                                            onPressed: () => _removeFareRow(index),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          )
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),

                          // ================= BUTTONS =================
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 130,
                                height: 42,
                                child: ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7F8C8D),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                      side: const BorderSide(color: Colors.black38),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                ),
                              ),
                              SizedBox(
                                width: 130,
                                height: 42,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting ? null : _submitForm,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00B074),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                      side: const BorderSide(color: Colors.black38),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: _isSubmitting
                                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= FIELD BUILDERS =================

  Widget _buildMiniTextField({required TextEditingController controller, required String hint, bool isNumber = false}) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFCCCCCC)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 11, color: Colors.black38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({required String label, required TextEditingController controller, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextField(
            controller: controller,
            readOnly: true,
            onTap: onTap,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'YYYY-MM-DD',
              suffixIcon: Icon(Icons.calendar_today, size: 16, color: Colors.black54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: Text(hint, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTripleInputGroup({
    required String label,
    required TextEditingController controller1,
    required String hint1,
    required TextEditingController controller2,
    required String hint2,
    required TextEditingController controller3,
    required String hint3,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: hint1,
                    hintStyle: const TextStyle(fontSize: 11, color: Colors.black45),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: hint2,
                    hintStyle: const TextStyle(fontSize: 11, color: Colors.black45),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller3,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: hint3,
                    hintStyle: const TextStyle(fontSize: 11, color: Colors.black45),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}