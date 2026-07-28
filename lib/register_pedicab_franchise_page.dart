import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pedicab_franchise_renewal_page.dart';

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

class RegisterPedicabFranchisePage extends StatefulWidget {
  const RegisterPedicabFranchisePage({super.key});

  @override
  State<RegisterPedicabFranchisePage> createState() => _RegisterPedicabFranchisePageState();
}

class _RegisterPedicabFranchisePageState extends State<RegisterPedicabFranchisePage> {
  final _formKey = GlobalKey<FormState>();
  final SupabaseClient _supabase = Supabase.instance.client;

  // Controllers
  final TextEditingController _operatorLastNameController = TextEditingController();
  final TextEditingController _operatorFirstNameController = TextEditingController();
  final TextEditingController _operatorMiddleNameController = TextEditingController();
  final TextEditingController _resAddressController = TextEditingController();
  final TextEditingController _telNoController = TextEditingController();

  final TextEditingController _applicationNoController = TextEditingController();
  final TextEditingController _paradaRouteController = TextEditingController();
  final TextEditingController _expirationDateController = TextEditingController();
  final TextEditingController _pedicabBodyNoController = TextEditingController();
  final TextEditingController _cityPlateNoController = TextEditingController();

  final TextEditingController _driverLastNameController = TextEditingController();
  final TextEditingController _driverFirstNameController = TextEditingController();
  final TextEditingController _driverMiddleNameController = TextEditingController();
  final TextEditingController _driverAddressController = TextEditingController();

  final TextEditingController _beneficiaryNameController = TextEditingController();
  final TextEditingController _beneficiaryAddressController = TextEditingController();

  final List<PedicabFareItem> _fareList = [
    PedicabFareItem(destination: 'Zone 1 to Zone 2', regular: '20', discounted: '16'),
  ];

  // ignore: prefer_final_fields
  String? _selectedStatus = 'Pending';
  bool _isSubmitting = false;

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

  void _addFareRow() {
    setState(() {
      _fareList.add(PedicabFareItem());
    });
  }

  void _removeFareRow(int index) {
    if (_fareList.length > 1) {
      setState(() {
        _fareList[index].dispose();
        _fareList.removeAt(index);
      });
    }
  }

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
      final driverFullName = '${_driverFirstNameController.text.trim()} ${_driverMiddleNameController.text.trim()} ${_driverLastNameController.text.trim()}'.replaceAll(RegExp(r'\s+'), ' ').trim();

      final List<Map<String, String>> fareData = _fareList.map((item) {
        return {
          'destination': item.destinationController.text.trim(),
          'regular': item.regularFareController.text.trim(),
          'discounted': item.discountedFareController.text.trim(),
        };
      }).toList();

      final String fareJsonString = jsonEncode(fareData);

      final insertedData = await _supabase.from('franchises').insert({
        'type': 'Pedicab',
        'operator_name': operatorFullName.isNotEmpty ? operatorFullName : null,
        'operator_last_name': _operatorLastNameController.text.trim(),
        'operator_first_name': _operatorFirstNameController.text.trim(),
        'operator_middle': _operatorMiddleNameController.text.trim(),
        'residential_address': _resAddressController.text.trim(),
        'tel_no': _telNoController.text.trim(),
        'application_no': _applicationNoController.text.trim(),
        'parada_route': _paradaRouteController.text.trim(),
        'status': _selectedStatus ?? 'Pending',
        'expiration_date': _expirationDateController.text.trim().isNotEmpty ? _expirationDateController.text.trim() : null,
        'fare': fareJsonString,
        'driver_name': driverFullName.isNotEmpty ? driverFullName : null,
        'driver_address': _driverAddressController.text.trim(),
        'plate_number': _pedicabBodyNoController.text.trim(),
        'city_plate_no': _cityPlateNoController.text.trim(),
        'beneficiary_name': _beneficiaryNameController.text.trim(),
        'beneficiary_address': _beneficiaryAddressController.text.trim(),
      }).select().single();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedicab Franchise registered successfully!'),
          backgroundColor: Color(0xFF00B074),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PedicabFranchiseRenewalPage(
            franchiseData: insertedData,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error registering pedicab franchise: $e'), backgroundColor: Colors.red),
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
        title: const Text('Register Pedicab Franchise'),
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
                const Text('Pedicab Franchise Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Application No.', _applicationNoController)),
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

                // Dynamic Fare Matrix UI (Ginagamit ang _addFareRow at _removeFareRow)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Fare Adjustment Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF00B074)),
                      onPressed: _addFareRow,
                    ),
                  ],
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _fareList.length,
                  itemBuilder: (context, index) {
                    final item = _fareList[index];
                    return Row(
                      children: [
                        Expanded(flex: 4, child: _buildTextField('Destination', item.destinationController)),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: _buildTextField('Regular', item.regularFareController)),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: _buildTextField('Discounted', item.discountedFareController)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeFareRow(index),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B074),
                      foregroundColor: Colors.white,
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Submit Pedicab Registration', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.black26),
          ),
          child: TextField(
            controller: controller,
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