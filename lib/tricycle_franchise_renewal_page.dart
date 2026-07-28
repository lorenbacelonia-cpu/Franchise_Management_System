import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TricycleFranchiseRenewalPage extends StatefulWidget {
  const TricycleFranchiseRenewalPage({super.key});

  @override
  State<TricycleFranchiseRenewalPage> createState() => _TricycleFranchiseRenewalPageState();
}

class _TricycleFranchiseRenewalPageState extends State<TricycleFranchiseRenewalPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _franchises = [];
  bool _isLoading = true;
  bool _isSaving = false;

  // Pagination Variables
  int _currentPage = 1;
  int _totalCount = 0;
  final int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _fetchFranchises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ================= SUPABASE FETCH DATA =================
  Future<void> _fetchFranchises() async {
    setState(() => _isLoading = true);

    try {
      final queryText = _searchController.text.trim();
      
      final from = (_currentPage - 1) * _pageSize;
      final to = from + _pageSize - 1;

      // 1. Kumuha ng Data Rows at Total Count
      var dataQuery = _supabase
          .from('franchises')
          .select()
          .eq('type', 'Tricycle');

      if (queryText.isNotEmpty) {
        dataQuery = dataQuery.or(
          'operator_name.ilike.%$queryText%,plate_number.ilike.%$queryText%,city_plate_no.ilike.%$queryText%'
        );
      }

      // Fetch ALL entries for total count, then range filter
      final List<dynamic> fullList = await dataQuery;
      
      final List<Map<String, dynamic>> response = await dataQuery
          .order('created_at', ascending: false)
          .range(from, to);

      if (mounted) {
        setState(() {
          _franchises = List<Map<String, dynamic>>.from(response);
          _totalCount = fullList.length;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= LOCAL STATUS CHANGE =================
  void _markAsRenewed(int index) {
    setState(() {
      _franchises[index]['status'] = 'Active';
      final nextYear = DateTime.now().add(const Duration(days: 365));
      _franchises[index]['expiration_date'] = "${nextYear.year}-${nextYear.month.toString().padLeft(2, '0')}-${nextYear.day.toString().padLeft(2, '0')}";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Set ${_franchises[index]['operator_name'] ?? 'Franchise'} to Active. Click SAVE to apply.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ================= SUPABASE SAVE CHANGES =================
  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);

    try {
      for (var item in _franchises) {
        await _supabase.from('franchises').update({
          'status': item['status'],
          'expiration_date': item['expiration_date'],
        }).eq('id', item['id']);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Franchise renewals saved successfully!'),
            backgroundColor: Color(0xFF00B074),
          ),
        );
        _fetchFranchises();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save changes: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (_totalCount / _pageSize).ceil();

    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              physics: const BouncingScrollPhysics(),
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
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.autorenew_rounded, size: 22, color: Colors.black87),
                            ),
                            const SizedBox(width: 14),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Process Tricycle Franchise Renewal',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                Text(
                                  'Renewal Portal',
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

                  // ================= MAIN CONTAINER =================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4F4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDCDCDC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title & Search Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Process Tricycle Franchise Renewal Portal',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Manage and approve tricycle franchise renewals.',
                                  style: TextStyle(fontSize: 12, color: Colors.black54, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ),

                            // Search Bar
                            SizedBox(
                              width: 280,
                              height: 38,
                              child: TextField(
                                controller: _searchController,
                                onSubmitted: (_) {
                                  _currentPage = 1;
                                  _fetchFranchises();
                                },
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: 'Search by Plate, Name, or QR...',
                                  hintStyle: const TextStyle(fontSize: 12, color: Colors.black45),
                                  prefixIcon: const Icon(Icons.search, size: 18, color: Colors.black54),
                                  filled: true,
                                  fillColor: const Color(0xFFD9D9D9),
                                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // ================= SCROLLABLE TABLE CONTAINER =================
                        Container(
                          constraints: const BoxConstraints(maxHeight: 450),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black26),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 800),
                                  child: Table(
                                    columnWidths: const {
                                      0: FlexColumnWidth(2.5), 
                                      1: FlexColumnWidth(1.5), 
                                      2: FlexColumnWidth(2.5), 
                                      3: FlexColumnWidth(1.5), 
                                      4: FlexColumnWidth(1.5), 
                                    },
                                    children: [
                                      // Table Header
                                      TableRow(
                                        decoration: const BoxDecoration(color: Color(0xFF1E1E1E)),
                                        children: [
                                          _buildHeaderCell('Operator Name'),
                                          _buildHeaderCell('Plate No.'),
                                          _buildHeaderCell('Route/Parada'),
                                          _buildHeaderCell('Status'),
                                          _buildHeaderCell('Actions', align: TextAlign.center),
                                        ],
                                      ),

                                      // Table Rows
                                      if (_isLoading)
                                        const TableRow(
                                          children: [
                                            SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
                                            SizedBox(),
                                            SizedBox(),
                                            SizedBox(),
                                            SizedBox(),
                                          ],
                                        )
                                      else if (_franchises.isEmpty)
                                        const TableRow(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.all(20.0),
                                              child: Text('No franchise records found.', style: TextStyle(color: Colors.black54)),
                                            ),
                                            SizedBox(),
                                            SizedBox(),
                                            SizedBox(),
                                            SizedBox(),
                                          ],
                                        )
                                      else
                                        ..._franchises.asMap().entries.map((entry) {
                                          int index = entry.key;
                                          Map<String, dynamic> item = entry.value;

                                          String name = item['operator_name'] ?? '${item['operator_first_name'] ?? ''} ${item['operator_last_name'] ?? ''}'.trim();
                                          String plate = item['plate_number'] ?? item['city_plate_no'] ?? 'N/A';
                                          String route = item['parada_route'] ?? 'N/A';
                                          String status = item['status'] ?? 'Pending';

                                          return TableRow(
                                            decoration: const BoxDecoration(
                                              border: Border(bottom: BorderSide(color: Colors.black12)),
                                            ),
                                            children: [
                                              _buildDataCell(name.isEmpty ? 'N/A' : name),
                                              _buildDataCell(plate),
                                              _buildDataCell(route),
                                              _buildStatusCell(status),
                                              _buildActionCell(index),
                                            ],
                                          );
                                        }),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ================= FOOTER CONTROLS =================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Pagination
                            Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF9EA3A8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Showing ${_franchises.isEmpty ? 0 : 1}/${_totalCount == 0 ? 1 : _totalCount}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: _currentPage > 1
                                        ? () {
                                            setState(() => _currentPage--);
                                            _fetchFranchises();
                                          }
                                        : null,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFD9D9D9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_back, size: 16, color: Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: _currentPage < totalPages
                                        ? () {
                                            setState(() => _currentPage++);
                                            _fetchFranchises();
                                          }
                                        : null,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFD9D9D9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_forward, size: 16, color: Colors.black87),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // SAVE BUTTON
                            SizedBox(
                              width: 120,
                              height: 40,
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00B074),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  elevation: 2,
                                ),
                                child: _isSaving
                                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ),
                          ],
                        )
                      ],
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

  // ================= TABLE CELL BUILDERS =================
  Widget _buildHeaderCell(String text, {TextAlign align = TextAlign.left}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        text,
        textAlign: align,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
      ),
    );
  }

  Widget _buildStatusCell(String status) {
    Color bg;
    Color fg = Colors.black87;

    switch (status.toLowerCase()) {
      case 'active':
        bg = const Color(0xFFA2E8C2);
        break;
      case 'pending':
        bg = const Color(0xFFFFF195);
        break;
      case 'expired':
      case 'inactive':
      case 'suspended':
        bg = const Color(0xFFFF9494);
        break;
      default:
        bg = Colors.grey.shade300;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          status,
          style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 11),
        ),
      ),
    );
  }

  Widget _buildActionCell(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Center(
        child: SizedBox(
          height: 32,
          child: ElevatedButton.icon(
            onPressed: () => _markAsRenewed(index),
            icon: const Icon(Icons.autorenew, size: 14, color: Colors.black87),
            label: const Text(
              'Renew',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF63A0FF),
              elevation: 1,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}