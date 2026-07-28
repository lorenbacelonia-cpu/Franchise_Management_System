import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Helper class para sa dynamic Fare Matrix row
class PedicabFareItem {
  TextEditingController destinationController = TextEditingController();
  TextEditingController regularFareController = TextEditingController();
  TextEditingController discountedFareController = TextEditingController();

  PedicabFareItem({String destination = '', String regular = '', String discounted = ''}) {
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

class PedicabFranchiseRenewalPage extends StatefulWidget {
  // Tanggapin ang franchiseData mula sa registration
  final Map<String, dynamic>? franchiseData;

  const PedicabFranchiseRenewalPage({super.key, this.franchiseData});

  @override
  State<PedicabFranchiseRenewalPage> createState() => _PedicabFranchiseRenewalPageState();
}

class _PedicabFranchiseRenewalPageState extends State<PedicabFranchiseRenewalPage> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Operator Controllers
  final TextEditingController _operatorLastNameController = TextEditingController();
  final TextEditingController _operatorFirstNameController = TextEditingController();
  final TextEditingController _operatorMiddleNameController = TextEditingController();
  final TextEditingController _resAddressController = TextEditingController();
  final TextEditingController _telNoController = TextEditingController();

  // Franchise Details Controllers
  final TextEditingController _applicationNoController = TextEditingController();
  final TextEditingController _paradaRouteController = TextEditingController();
  final TextEditingController _expirationDateController = TextEditingController();
  final TextEditingController _pedicabBodyNoController = TextEditingController();
  final TextEditingController _cityPlateNoController = TextEditingController();

  // Driver Controllers
  final TextEditingController _driverLastNameController = TextEditingController();
  final TextEditingController _driverFirstNameController = TextEditingController();
  final TextEditingController _driverMiddleNameController = TextEditingController();
  final TextEditingController _driverAddressController = TextEditingController();

  // Beneficiary Controllers
  final TextEditingController _beneficiaryNameController = TextEditingController();
  final TextEditingController _beneficiaryAddressController = TextEditingController();

  // Dynamic Fare List
  final List<PedicabFareItem> _fareList = [];

  // Dropdown / Form state
  String? _selectedStatus;
  bool _isSubmitting = false;
  int? _franchiseId;

  @override
  void initState() {
    super.initState();
    // Awtomatikong i-autofill ang mga field gamit ang pinaram na franchiseData
    _populateFieldsFromData();
  }

  // ================= AUTO-FILL FUNCTION =================
  void _populateFieldsFromData() {
    final data = widget.franchiseData;
    if (data == null) return;

    // Kunin ang Record ID mula sa Supabase para sa UPDATE query
    _franchiseId = data['id'];

    // Operator Details
    _operatorLastNameController.text = data['operator_last_name'] ?? '';
    _operatorFirstNameController.text = data['operator_first_name'] ?? '';
    _operatorMiddleNameController.text = data['operator_middle'] ?? '';
    _resAddressController.text = data['residential_address'] ?? '';
    _telNoController.text = data['tel_no'] ?? '';

    // Franchise Details
    _applicationNoController.text = data['application_no'] ?? '';
    _paradaRouteController.text = data['parada_route'] ?? '';
    _selectedStatus = data['status'] ?? 'Active';
    _expirationDateController.text = data['expiration_date'] ?? '';
    _pedicabBodyNoController.text = data['plate_number'] ?? data['pedicab_body_no'] ?? '';
    _cityPlateNoController.text = data['city_plate_no'] ?? '';

    // Driver Details
    _driverAddressController.text = data['driver_address'] ?? '';
    if (data['driver_name'] != null && (data['driver_name'] as String).isNotEmpty) {
      List<String> nameParts = (data['driver_name'] as String).split(' ');
      if (nameParts.isNotEmpty) _driverFirstNameController.text = nameParts.first;
      if (nameParts.length > 1) _driverLastNameController.text = nameParts.last;
      if (nameParts.length > 2) _driverMiddleNameController.text = nameParts[1];
    }

    // Beneficiary Details
    _beneficiaryNameController.text = data['beneficiary_name'] ?? '';
    _beneficiaryAddressController.text = data['beneficiary_address'] ?? '';

    // Decode & Populate Fare Matrix (JSON String -> List)
    if (data['fare'] != null && (data['fare'] as String).isNotEmpty) {
      try {
        List<dynamic> parsedFareList = jsonDecode(data['fare']);
        for (var item in parsedFareList) {
          _fareList.add(
            PedicabFareItem(
              destination: item['destination'] ?? '',
              regular: item['regular'] ?? '',
              discounted: item['discounted'] ?? '',
            ),
          );
        }
      } catch (e) {
        debugPrint('Error decoding fare matrix: $e');
      }
    }

    // Kung walang laman ang fare list, maglagay ng kahit 1 blank row
    if (_fareList.isEmpty) {
      _fareList.add(PedicabFareItem());
    }
  }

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
    _pedicabBodyNoController.dispose();
    _cityPlateNoController.dispose();
    _driverLastNameController.dispose();
    _driverFirstNameController.dispose();
    _driverMiddleNameController.dispose();
    _driverAddressController.dispose();
    _beneficiaryNameController.dispose();
    _beneficiaryAddressController.dispose();
    for (var item in _fareList) {
      item.dispose();
    }
    super.dispose();
  }

  // Date picker para sa Expiration Date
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

  // SUBMIT / UPDATE PROCESS
  Future<void> _processPedicabRenewal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final operatorFullName = '${_operatorFirstNameController.text.trim()} ${_operatorMiddleNameController.text.trim()} ${_operatorLastNameController.text.trim()}'.replaceAll(RegExp(r'\s+'), ' ').trim();
      final driverFullName = '${_driverFirstNameController.text.trim()} ${_driverMiddleNameController.text.trim()} ${_driverLastNameController.text.trim()}'.replaceAll(RegExp(r'\s+'), ' ').trim();

      // Fare Matrix serialization
      final List<Map<String, String>> fareData = _fareList.map((item) {
        return {
          'destination': item.destinationController.text.trim(),
          'regular': item.regularFareController.text.trim(),
          'discounted': item.discountedFareController.text.trim(),
        };
      }).toList();

      final String fareJsonString = jsonEncode(fareData);

      // Kung may `_franchiseId`, gagawin ay UPDATE sa Supabase
      if (_franchiseId != null) {
        await _supabase.from('franchises').update({
          'type': 'Pedicab',
          'status': _selectedStatus ?? 'Active',
          'expiration_date': _expirationDateController.text.trim(),
          'operator_name': operatorFullName,
          'operator_last_name': _operatorLastNameController.text.trim(),
          'operator_first_name': _operatorFirstNameController.text.trim(),
          'operator_middle': _operatorMiddleNameController.text.trim(),
          'residential_address': _resAddressController.text.trim(),
          'tel_no': _telNoController.text.trim(),
          'parada_route': _paradaRouteController.text.trim(),
          'fare': fareJsonString,
          'driver_name': driverFullName,
          'driver_address': _driverAddressController.text.trim(),
          'plate_number': _pedicabBodyNoController.text.trim(),
          'city_plate_no': _cityPlateNoController.text.trim(),
          'beneficiary_name': _beneficiaryNameController.text.trim(),
          'beneficiary_address': _beneficiaryAddressController.text.trim(),
        }).eq('id', _franchiseId!);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedicab Franchise Renewal processed successfully!'),
          backgroundColor: Color(0xFF00B074),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error renewing Pedicab Franchise: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      appBar: AppBar(
        title: const Text('Process Pedicab Franchise Renewal'),
        backgroundColor: const Color(0xFF00B074),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Application Info Status Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blueAccent),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_bike, color: Colors.blueAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Renewal for Pedicab Application No: ${_applicationNoController.text.isNotEmpty ? _applicationNoController.text : "N/A"}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Operator Information Section
                const Text('Operator Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Last Name', _operatorLastNameController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('First Name', _operatorFirstNameController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('Middle Name', _operatorMiddleNameController)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(flex: 2, child: _buildTextField('Address', _resAddressController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('Tel No.', _telNoController)),
                  ],
                ),

                const SizedBox(height: 24),

                // Pedicab Franchise Details Section
                const Text('Pedicab Franchise Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Application No.', _applicationNoController, readOnly: true)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('Parada / Route', _paradaRouteController)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildDateField('Expiration Date', _expirationDateController, () => _selectExpirationDate(context)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Pedicab / Body No.', _pedicabBodyNoController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('City Plate No.', _cityPlateNoController)),
                  ],
                ),

                const SizedBox(height: 24),

                // Driver Details
                const Text('Driver Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Driver Last Name', _driverLastNameController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('Driver First Name', _driverFirstNameController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildTextField('Driver Middle Name', _driverMiddleNameController)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField('Driver Address', _driverAddressController),

                const SizedBox(height: 24),

                // Fare Matrix Section
                const Text('Fare Adjustment Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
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
                            child: _buildTextField('Destination', item.destinationController),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: _buildTextField('Regular (₱)', item.regularFareController),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: _buildTextField('Discounted (₱)', item.discountedFareController),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _processPedicabRenewal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B074),
                      foregroundColor: Colors.white,
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Confirm & Process Pedicab Renewal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper Methods
  Widget _buildTextField(String label, TextEditingController controller, {bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: readOnly ? const Color(0xFFE0E0E0) : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.black26),
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            style: const TextStyle(fontSize: 12),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.black26),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.text.isEmpty ? 'YYYY-MM-DD' : controller.text,
                  style: TextStyle(fontSize: 12, color: controller.text.isEmpty ? Colors.black38 : Colors.black87),
                ),
                const Icon(Icons.calendar_today, size: 14, color: Colors.black54),
              ],
            ),
          ),
        ),
      ],
    );
  }
}