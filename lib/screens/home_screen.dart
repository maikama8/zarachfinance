import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/database_helper.dart';
import '../models/payment_schedule.dart';
import '../platform_channels/device_identifier_channel.dart';
import '../widgets/steel_theme.dart';
import 'payment_screen.dart';
import 'payment_schedule_screen.dart';
import 'release_code_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _db = DatabaseHelper();

  PaymentSchedule? _nextPayment;
  double _remainingBalance = 0.0;
  String _deviceStatus = 'Active';
  String _customerName = '';
  String _deviceLabel = '';
  int _instalmentsLeft = 0;
  String _releaseCode = '';
  List<String> _recentNotifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final upcomingPayments = await _db.getUpcomingPayments();
      if (upcomingPayments.isNotEmpty) {
        _nextPayment = upcomingPayments.first;
      } else {
        _nextPayment = null;
      }

      final allSchedules = await _db.getAllPaymentSchedules();
      _remainingBalance = allSchedules
          .where((s) => s.status != PaymentStatus.paid)
          .fold(0.0, (sum, s) => sum + s.amount);
      _instalmentsLeft =
          allSchedules.where((s) => s.status != PaymentStatus.paid).length;

      final isLocked = await _db.getLockState();
      if (isLocked) {
        _deviceStatus = 'Locked';
      } else if (_remainingBalance == 0.0) {
        _deviceStatus = 'Paid Off';
      } else {
        _deviceStatus = 'Active';
      }

      await _loadIdentity();

      _recentNotifications = [
        'Payment reminder: Due in 3 days',
        'Payment received successfully',
      ];
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadIdentity() async {
    _customerName = '';
    _deviceLabel = '';
    _releaseCode = '';
    try {
      final info = await DeviceIdentifierChannel().getDeviceInfo();
      final brand = (info['manufacturer'] ?? info['brand'] ?? '').trim();
      final model = (info['model'] ?? '').trim();
      final label = [brand, model].where((part) => part.isNotEmpty).join(' ');
      if (label.isNotEmpty) _deviceLabel = label;
    } catch (_) {}

    const nameKeys = [
      'backend_customerName',
      'backend_customer_name',
      'backend_name',
      'backend_fullName',
      'backend_full_name',
      'customer_name',
      'customerName',
    ];
    for (final key in nameKeys) {
      final cfg = await _db.getDeviceConfig(key);
      final value = cfg?.value.trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        _customerName = value;
        break;
      }
    }

    if (_remainingBalance == 0.0) {
      const codeKeys = [
        'release_code',
        'backend_releaseCode',
        'backend_release_code',
      ];
      for (final key in codeKeys) {
        final cfg = await _db.getDeviceConfig(key);
        final value = cfg?.value.trim() ?? '';
        if (value.isNotEmpty && value.toLowerCase() != 'null') {
          _releaseCode = value;
          break;
        }
      }
    }
  }

  String get _initials {
    final source = _customerName.trim();
    if (source.isEmpty) return '—';
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  String get _dueNote {
    if (_nextPayment == null) return 'NO DUE DATE';
    final days = _nextPayment!.dueDate.difference(DateTime.now()).inDays;
    if (days < 0) return 'OVERDUE';
    if (days == 0) return 'DUE TODAY';
    if (days == 1) return 'DUE IN 1 DAY';
    return 'DUE IN $days DAYS';
  }

  bool get _balanceCleared => _remainingBalance == 0.0;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final locked = _deviceStatus == 'Locked';
    final open = _deviceStatus == 'Paid Off';

    return Scaffold(
      backgroundColor: Steel.ink,
      body: SafeArea(
        child: Column(
          children: [
            const SteelCounterBar(mark: 'HANDSET'),
            Expanded(
              child: RefreshIndicator(
                color: Steel.paper,
                backgroundColor: Steel.panel,
                onRefresh: _loadDashboardData,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Steel.line),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF25291F), Color(0xFF1A1D15)],
                            ),
                          ),
                          child: Text(
                            _initials,
                            style: const TextStyle(
                              fontFamily: Steel.fontFamily,
                              color: Steel.paper,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CUSTOMER',
                                style: TextStyle(
                                  fontFamily: Steel.fontFamily,
                                  color: Steel.muted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.6,
                                ),
                              ),
                              Text(
                                _customerName.isEmpty ? 'Not on file' : _customerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: Steel.fontFamily,
                                  color: Steel.text,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SteelPriceTag(
                      device: _deviceLabel.isEmpty
                          ? 'THIS HANDSET'
                          : _deviceLabel.toUpperCase(),
                      balance: _remainingBalance,
                      leftNote: _instalmentsLeft == 1
                          ? '1 INSTALMENT LEFT'
                          : '$_instalmentsLeft INSTALMENTS LEFT',
                      rightNote: _dueNote,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: const BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(color: Steel.line),
                        ),
                      ),
                      child: Column(
                        children: [
                          SteelReceiptRow(
                            label: 'NEXT PAYMENT',
                            value: _nextPayment == null
                                ? 'NONE'
                                : Steel.money(_nextPayment!.amount),
                          ),
                          SteelReceiptRow(
                            label: 'DUE',
                            value: _nextPayment == null
                                ? '—'
                                : DateFormat('dd MMM yyyy')
                                    .format(_nextPayment!.dueDate)
                                    .toUpperCase(),
                            valueColor: Steel.paper,
                          ),
                          SteelReceiptRow(
                            label: 'DEVICE',
                            value: _deviceStatus.toUpperCase(),
                            valueColor: open
                                ? Steel.ok
                                : locked
                                    ? Steel.paper
                                    : Steel.text,
                            mark: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SteelLockBand(
                      open: open && !locked,
                      state: locked
                          ? 'DEVICE LOCKED'
                          : open
                              ? 'DEVICE OPEN'
                              : 'DEVICE ACTIVE',
                      chip: _balanceCleared ? 'BALANCE CLEAR' : 'NO RELEASE',
                      note: locked
                          ? 'This handset stays locked until the balance reaches zero.'
                          : open
                              ? 'Balance is clear. Restrictions can be released with the shop code.'
                              : 'Payments are current. The handset stays on the finance plan.',
                    ),
                    const SizedBox(height: 14),
                    SteelReleaseBlock(
                      cleared: _balanceCleared,
                      code: _releaseCode,
                    ),
                    if (_balanceCleared) ...[
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ReleaseCodeScreen(),
                            ),
                          ).then((_) => _loadDashboardData());
                        },
                        child: const Text('ENTER RELEASE CODE'),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _showContactSupport,
                        child: const Text('CONTACT SUPPORT'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'NOTICES',
                      style: TextStyle(
                        fontFamily: Steel.fontFamily,
                        color: Steel.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_recentNotifications.isEmpty)
                      const Text(
                        'No recent notifications',
                        style: TextStyle(
                          fontFamily: Steel.fontFamily,
                          color: Steel.dim,
                        ),
                      )
                    else
                      ..._recentNotifications.map((notification) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: Steel.panel,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3),
                              side: const BorderSide(color: Steel.line),
                            ),
                            child: ListTile(
                              dense: true,
                              leading: const Icon(Icons.notifications_none, color: Steel.paper),
                              title: Text(
                                notification,
                                style: const TextStyle(
                                  fontFamily: Steel.fontFamily,
                                  color: Steel.text,
                                  fontSize: 13,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0x24EDF3DB))),
                color: Color(0xFF14160F),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PaymentScreen(),
                          ),
                        ).then((_) => _loadDashboardData());
                      },
                      child: const Text('COLLECT PAYMENT'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PaymentScheduleScreen(),
                        ),
                      );
                    },
                    child: const Text('SCHEDULE'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phone: 1-800-FINANCE'),
            SizedBox(height: 8),
            Text('Email: support@devicefinance.com'),
            SizedBox(height: 8),
            Text('Hours: Mon-Fri 9AM-5PM'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
