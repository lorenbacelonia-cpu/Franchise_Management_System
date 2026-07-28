import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_admin_page.dart';
import 'register_tricycle_franchise_page.dart';
import 'register_pedicab_franchise_page.dart';
import 'tricycle_franchise_renewal_page.dart';
import 'pedicab_franchise_renewal_page.dart';
import 'tricycle_generate_system_qr_code_page.dart'; 
import 'pedicab_generate_system_qr_code_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final SupabaseClient _supabase = Supabase.instance.client;

  String _selectedVehicleType = 'Tricycle';
  String _tableFilter = 'All';
  String _selectedTab = 'reviews';
  String _currentMenu = 'Overview';

  // === SIDEBAR COLLAPSE STATE ===
  bool _isSidebarCollapsed = false;

  // State variables para sa data mula sa Supabase
  List<Map<String, dynamic>> _reviewsData = [];
  List<Map<String, dynamic>> _complaintsData = [];

  int _totalFranchise = 0;
  int _activeFranchise = 0;
  int _pendingReviewsCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  // Taga-kuha ng lahat ng kinakailangang data sa Supabase base sa napiling vehicle type
  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final reviewsResponse = await _supabase.from('reviews').select();
      final complaintsResponse = await _supabase.from('complaints').select();

      final totalCountJson = await _supabase
          .from('franchises')
          .select('id')
          .eq('type', _selectedVehicleType);

      final activeCountJson = await _supabase
          .from('franchises')
          .select('id')
          .eq('type', _selectedVehicleType)
          .eq('status', 'Active');

      final pendingCountJson = await _supabase
          .from('reviews')
          .select('id')
          .eq('type', _selectedVehicleType);

      if (!mounted) return;

      setState(() {
        _reviewsData = List<Map<String, dynamic>>.from(reviewsResponse);
        _complaintsData = List<Map<String, dynamic>>.from(complaintsResponse);
        _totalFranchise = totalCountJson.length;
        _activeFranchise = activeCountJson.length;
        _pendingReviewsCount = pendingCountJson.length;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading dashboard data: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Navigation papunta sa Registration Pages
  Future<void> _navigateToRegistration() async {
    final navigator = Navigator.of(context);
    final Widget targetPage = _selectedVehicleType == 'Pedicab'
        ? const RegisterPedicabFranchisePage()
        : const RegisterTricycleFranchisePage();

    final result = await navigator.push(
      MaterialPageRoute(builder: (context) => targetPage),
    );

    if (result == true && mounted) {
      _fetchDashboardData();
    }
  }

  // Navigation papunta sa Renewal Pages
  Future<void> _navigateToRenewal() async {
    final navigator = Navigator.of(context);
    final Widget targetPage = _selectedVehicleType == 'Pedicab'
      ? const PedicabFranchiseRenewalPage()
      : const TricycleFranchiseRenewalPage();

    final result = await navigator.push(
      MaterialPageRoute(builder: (context) => targetPage),
    );

    if (result == true && mounted) {
      _fetchDashboardData();
    }
  }

  /// Dynamic Navigation papunta sa QR Code Generator Page
  Future<void> _navigateToGenerateQrCode() async {
    final navigator = Navigator.of(context);

    // 1. Tukuyin kung aling Page ang bubuksan base sa napiling vehicle type
    final Widget targetPage = _selectedVehicleType == 'Pedicab'
        ? const PedicabGenerateSystemQrCodePage()
        : const TricycleGenerateSystemQrCodePage();

    // 2. I-push ang napiling targetPage sa Navigator
    // ignore: unused_local_variable
    final result = await navigator.push(
      MaterialPageRoute(
        builder: (context) => targetPage,
      ),
    );

    if (mounted) {
      _fetchDashboardData();
    }
  }
  @override
  Widget build(BuildContext context) {
    // Client-side filtering para sa Tables
    List<Map<String, dynamic>> filteredReviews = _reviewsData.where((item) {
      final matchesVehicle = item['type']?.toString().toLowerCase() ==
          _selectedVehicleType.toLowerCase();
      if (_tableFilter == 'All') return matchesVehicle;
      return matchesVehicle &&
          item['type']?.toString().toLowerCase() ==
              _tableFilter.toLowerCase();
    }).toList();

    List<Map<String, dynamic>> filteredComplaints = _complaintsData.where((item) {
      final matchesVehicle = item['type']?.toString().toLowerCase() ==
          _selectedVehicleType.toLowerCase();
      if (_tableFilter == 'All') return matchesVehicle;
      return matchesVehicle &&
          item['type']?.toString().toLowerCase() ==
              _tableFilter.toLowerCase();
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          // ================= ANIMATED COLLAPSIBLE SIDEBAR =================
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            width: _isSidebarCollapsed ? 80 : 280,
            color: const Color(0xFF0F172A),
            child: Column(
              children: [
                // Header at Switch Toggle Button
                Tooltip(
                  message: _isSidebarCollapsed
                      ? 'Expand Sidebar'
                      : 'Collapse Sidebar',
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isSidebarCollapsed = !_isSidebarCollapsed;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 24, horizontal: 16),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: _isSidebarCollapsed
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00B074),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.local_taxi_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          if (!_isSidebarCollapsed) ...[
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TRANSIT_AM',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  Text(
                                    'Admin Management',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_left_rounded,
                              color: Color(0xFF64748B),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(color: Color(0xFF1E293B), height: 1),
                const SizedBox(height: 16),

                // Sidebar Menu Items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _buildSidebarItem(
                        Icons.grid_view_rounded,
                        'Overview',
                        isActive: _currentMenu == 'Overview',
                      ),
                      _buildSidebarItem(
                        Icons.settings_rounded,
                        'System Settings',
                        isActive: _currentMenu == 'System Settings',
                      ),
                    ],
                  ),
                ),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: InkWell(
                    onTap: () async {
                      final navigator = Navigator.of(context);
                      await _supabase.auth.signOut();
                      navigator.pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginAdminPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            color: Color(0xFFF87171),
                            size: 18,
                          ),
                          if (!_isSidebarCollapsed) ...[
                            const SizedBox(width: 10),
                            const Text(
                              'Log Out System',
                              style: TextStyle(
                                color: Color(0xFFF87171),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ================= MAIN VIEW CONTAINER =================
          Expanded(
            child: SelectionArea(
              child: Column(
                children: [
                  // TOP DASHBOARD NAVIGATION HEADER
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Dashboard ($_selectedVehicleType)',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const Text(
                              'Manage and monitor your vehicle fleet parameters here.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFCBD5E1),
                              width: 1.5,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedVehicleType,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF475569),
                                size: 18,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                                fontSize: 13,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Tricycle',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.electric_moped_rounded,
                                        size: 16,
                                        color: Color(0xFF00B074),
                                      ),
                                      SizedBox(width: 8),
                                      Text('Vehicle Type: Tricycle'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'Pedicab',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.pedal_bike_rounded,
                                        size: 16,
                                        color: Color(0xFF00B074),
                                      ),
                                      SizedBox(width: 8),
                                      Text('Vehicle Type: Pedicab'),
                                    ],
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedVehicleType = value);
                                  _fetchDashboardData();
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // CORE OPERATIONAL GRID AREA
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF00B074),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchDashboardData,
                            color: const Color(0xFF00B074),
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(40.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // KPI MATRIX OVERVIEW
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildKPICard(
                                          'Total $_selectedVehicleType',
                                          _totalFranchise.toString(),
                                          'Registered in system',
                                          Icons.people_alt_rounded,
                                          const Color(0xFF94A3B8),
                                        ),
                                      ),
                                      const SizedBox(width: 24),
                                      Expanded(
                                        child: _buildKPICard(
                                          'Active $_selectedVehicleType',
                                          _activeFranchise.toString(),
                                          'Currently operational',
                                          Icons.check_circle_rounded,
                                          const Color(0xFF00B074),
                                        ),
                                      ),
                                      const SizedBox(width: 24),
                                      Expanded(
                                        child: _buildKPICard(
                                          'Pending Reviews',
                                          _pendingReviewsCount.toString(),
                                          'Awaiting approval',
                                          Icons.error_outline_rounded,
                                          const Color(0xFFD97706),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 40),

                                  // DYNAMIC QUICK ACTIONS GRID
                                  const Text(
                                    'Quick Actions',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  GridView.count(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    crossAxisCount: 4,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 2.2,
                                    children: [
                                      _buildQuickActionCard(
                                        icon: Icons.person_add_alt_1_outlined,
                                        title: 'Register $_selectedVehicleType',
                                        subtitle:
                                            'Add new $_selectedVehicleType franchise',
                                        onTap: _navigateToRegistration,
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.autorenew_rounded,
                                        title:
                                            'Process Renewal $_selectedVehicleType',
                                        subtitle:
                                            'Renewal Portal $_selectedVehicleType franchises',
                                        onTap: _navigateToRenewal,
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.qr_code_scanner_rounded,
                                        title: 'Generate $_selectedVehicleType QR',
                                        subtitle: 'Generate system QR Code',
                                        onTap: _navigateToGenerateQrCode,
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.warning_amber_rounded,
                                        title: 'Violation Entry',
                                        subtitle: 'Violation Tracking',
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Navigating to Violation Entry...'),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.person_outline_rounded,
                                        title: 'Driver & Operator Registry',
                                        subtitle: 'Management',
                                        useCustomAvatar: true,
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Navigating to Registry...'),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.group_outlined,
                                        title: 'Franchise Records',
                                        subtitle:
                                            'View and update franchise data',
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Navigating to Franchise Records...'),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons.bar_chart_rounded,
                                        title: 'Reports & Analytics',
                                        subtitle:
                                            'Generate visual data and reports',
                                        isAnalyticsIcon: true,
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Navigating to Reports & Analytics...'),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildQuickActionCard(
                                        icon: Icons
                                            .remove_circle_outline_rounded,
                                        title: 'Franchise Deactivation',
                                        subtitle:
                                            'Deactivate and cancel unit records',
                                        isDeactivateIcon: true,
                                        onTap: () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Navigating to Franchise Deactivation...'),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 40),

                                  // DESKTOP DATA TABULAR MATRICES
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(24),
                                          child: Row(
                                            children: [
                                              _buildTabButton(
                                                'Pending Reviews',
                                                _selectedTab == 'reviews',
                                                () => setState(() =>
                                                    _selectedTab = 'reviews'),
                                              ),
                                              const SizedBox(width: 16),
                                              _buildTabButton(
                                                'Passenger Complaints',
                                                _selectedTab == 'complaints',
                                                () => setState(() =>
                                                    _selectedTab =
                                                        'complaints'),
                                              ),
                                              const Spacer(),
                                              const Text(
                                                'Filter by: ',
                                                style: TextStyle(
                                                  color: Color(0xFF64748B),
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _buildFilterRadio('All'),
                                                  _buildFilterRadio('Tricycle'),
                                                  _buildFilterRadio('Pedicab'),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 24, right: 24, bottom: 16),
                                          child: Text(
                                            _selectedTab == 'reviews'
                                                ? 'Franchise waiting document review and approval'
                                                : 'Recent community reports submitted via QR code scan.',
                                            style: const TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                        Table(
                                          columnWidths: _selectedTab == 'reviews'
                                              ? const {
                                                  0: FlexColumnWidth(2),
                                                  1: FlexColumnWidth(1.2),
                                                  2: FlexColumnWidth(1),
                                                  3: FlexColumnWidth(1.2),
                                                  4: FlexColumnWidth(1.1),
                                                  5: FlexColumnWidth(1.3)
                                                }
                                              : const {
                                                  0: FlexColumnWidth(1.1),
                                                  1: FlexColumnWidth(2),
                                                  2: FlexColumnWidth(1.2),
                                                  3: FlexColumnWidth(1),
                                                  4: FlexColumnWidth(1.8),
                                                  5: FlexColumnWidth(1.3)
                                                },
                                          children: [
                                            TableRow(
                                              decoration: const BoxDecoration(
                                                  color: Color(0xFFF1F5F9)),
                                              children: _selectedTab == 'reviews'
                                                  ? [
                                                      'Operator Name',
                                                      'Vehicle Type',
                                                      'Body No.',
                                                      'Plate No.',
                                                      'Status',
                                                      'Action'
                                                    ]
                                                      .map((e) =>
                                                          _buildTableHeaderCell(
                                                              e))
                                                      .toList()
                                                  : [
                                                      'Ticket ID',
                                                      'Operator Name',
                                                      'Vehicle Type',
                                                      'Body No.',
                                                      'Complaint',
                                                      'Action'
                                                    ]
                                                      .map((e) =>
                                                          _buildTableHeaderCell(
                                                              e))
                                                      .toList(),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 240,
                                          child: Scrollbar(
                                            thumbVisibility: true,
                                            child: SingleChildScrollView(
                                              child: Table(
                                                defaultVerticalAlignment:
                                                    TableCellVerticalAlignment
                                                        .middle,
                                                columnWidths: _selectedTab ==
                                                        'reviews'
                                                    ? const {
                                                        0: FlexColumnWidth(2),
                                                        1: FlexColumnWidth(1.2),
                                                        2: FlexColumnWidth(1),
                                                        3: FlexColumnWidth(1.2),
                                                        4: FlexColumnWidth(1.1),
                                                        5: FlexColumnWidth(1.3)
                                                      }
                                                    : const {
                                                        0: FlexColumnWidth(1.1),
                                                        1: FlexColumnWidth(2),
                                                        2: FlexColumnWidth(1.2),
                                                        3: FlexColumnWidth(1),
                                                        4: FlexColumnWidth(1.8),
                                                        5: FlexColumnWidth(1.3)
                                                      },
                                                children: _selectedTab == 'reviews'
                                                    ? filteredReviews
                                                        .map((item) =>
                                                            _buildReviewsRow(
                                                              item['name']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['type']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['body_no']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['plate_no']
                                                                      ?.toString() ??
                                                                  '',
                                                            ))
                                                        .toList()
                                                    : filteredComplaints
                                                        .map((item) =>
                                                            _buildComplaintsRow(
                                                              item['ticket_id']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['name']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['type']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['body_no']
                                                                      ?.toString() ??
                                                                  '',
                                                              item['complaint']
                                                                      ?.toString() ??
                                                                  '',
                                                            ))
                                                        .toList(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI HELPER METHODS =================

  Widget _buildSidebarItem(IconData icon, String title,
      {required bool isActive}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF1E293B) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        contentPadding:
            EdgeInsets.symmetric(horizontal: _isSidebarCollapsed ? 8 : 16),
        leading: Icon(
          icon,
          color: isActive ? const Color(0xFF00B074) : const Color(0xFF94A3B8),
          size: 20,
        ),
        title: _isSidebarCollapsed
            ? null
            : Text(
                title,
                style: TextStyle(
                  color: isActive ? Colors.white : const Color(0xFF94A3B8),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
        onTap: () {
          setState(() => _currentMenu = title);
        },
      ),
    );
  }

  Widget _buildKPICard(String title, String value, String subtitle,
      IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool useCustomAvatar = false,
    bool isAnalyticsIcon = false,
    bool isDeactivateIcon = false,
  }) {
    Color iconBgColor = const Color(0xFFF1F5F9);
    Color iconColor = const Color(0xFF475569);

    if (isAnalyticsIcon) {
      iconBgColor = const Color(0xFFEFF6FF);
      iconColor = const Color(0xFF3B82F6);
    } else if (isDeactivateIcon) {
      iconBgColor = const Color(0xFFFEF2F2);
      iconColor = const Color(0xFFEF4444);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String text, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F172A) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF475569),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRadio(String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          // ignore: deprecated_member_use
          groupValue: _tableFilter,
          activeColor: const Color(0xFF00B074),
          visualDensity: VisualDensity.compact,
          // ignore: deprecated_member_use
          onChanged: (val) {
            if (val != null) {
              setState(() => _tableFilter = val);
            }
          },
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF334155),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildTableHeaderCell(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF475569),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  TableRow _buildReviewsRow(
      String name, String type, String bodyNo, String plateNo) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      children: [
        _buildTableCell(name, isBold: true),
        _buildTableCell(type),
        _buildTableCell(bodyNo),
        _buildTableCell(plateNo),
        _buildTableCell('Pending', isStatus: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            child: const Text(
              'Review',
              style: TextStyle(
                color: Color(0xFF00B074),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildComplaintsRow(
      String ticketId, String name, String type, String bodyNo, String complaint) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      children: [
        _buildTableCell(ticketId, isBold: true),
        _buildTableCell(name),
        _buildTableCell(type),
        _buildTableCell(bodyNo),
        _buildTableCell(complaint),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            child: const Text(
              'Resolve',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTableCell(String text,
      {bool isBold = false, bool isStatus = false}) {
    if (isStatus) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFFD97706),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        text,
        style: TextStyle(
          color: const Color(0xFF1E293B),
          fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
          fontSize: 13,
        ),
      ),
    );
  }
}