import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:developer' as developer;
import '../services/database_helper.dart';
import '../services/policy_manager.dart';
import '../models/payment_schedule.dart';
import '../platform_channels/emergency_call_channel.dart';
import '../widgets/steel_theme.dart';

/// Full-screen lock screen displayed when device is locked due to missed payment
/// Prevents user from accessing device until payment is made
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final EmergencyCallChannel _emergencyChannel = EmergencyCallChannel();
  final PolicyManager _policyManager = PolicyManager();
  
  double _remainingBalance = 0.0;
  double _overdueAmount = 0.0;
  String _storePhone = '';
  String _storeAddress = '';
  String? _customMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _hideSystemUI();
    _loadPaymentInfo();
  }

  /// Hide status bar and navigation bar for full-screen lock
  void _hideSystemUI() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  /// Load payment information from database
  Future<void> _loadPaymentInfo() async {
    try {
      developer.log('Loading payment info', name: 'LockScreen');
      
      // Get all payment schedules
      final allPayments = await _db.getAllPaymentSchedules();
      
      // Calculate remaining balance (all pending and overdue payments)
      _remainingBalance = allPayments
          .where((p) => p.status != PaymentStatus.paid)
          .fold(0.0, (sum, p) => sum + p.amount);
      
      // Calculate overdue amount
      final overduePayments = await _db.getOverduePayments();
      _overdueAmount = overduePayments.fold(0.0, (sum, p) => sum + p.amount);
      
      // Get store contact information from device config
      final phoneConfig = await _db.getDeviceConfig('store_phone');
      final addressConfig = await _db.getDeviceConfig('store_address');
      
      _storePhone = phoneConfig?.value ?? '+234 XXX XXX XXXX';
      _storeAddress = addressConfig?.value ?? 'Store Address Not Available';
      
      // Get custom lock message if present
      _customMessage = await _policyManager.getCustomLockMessage();
      
      setState(() {
        _isLoading = false;
      });
      
      developer.log(
        'Payment info loaded: balance=$_remainingBalance, overdue=$_overdueAmount, customMessage=${_customMessage != null}',
        name: 'LockScreen',
      );
    } catch (e) {
      developer.log(
        'Error loading payment info',
        name: 'LockScreen',
        error: e,
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Navigate to payment screen
  void _navigateToPayment() {
    developer.log('Navigating to payment screen', name: 'LockScreen');
    Navigator.pushNamed(context, '/payment');
  }

  /// Launch emergency dialer
  Future<void> _makeEmergencyCall() async {
    try {
      developer.log('Launching emergency dialer', name: 'LockScreen');
      await _emergencyChannel.launchEmergencyDialer();
    } catch (e) {
      developer.log(
        'Error launching emergency dialer',
        name: 'LockScreen',
        error: e,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to launch emergency dialer'),
            backgroundColor: Steel.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleared = _remainingBalance == 0.0;
    return WillPopScope(
      // Disable back button
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Steel.ink,
        body: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Steel.paper,
                  ),
                )
              : Column(
                  children: [
                    const SteelCounterBar(mark: 'LOCKED'),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SteelLockBand(
                              open: false,
                              state: 'DEVICE LOCKED',
                              chip: cleared ? 'BALANCE CLEAR' : 'NO RELEASE',
                              note: 'This handset stays locked until the balance reaches zero.',
                            ),
                            const SizedBox(height: 16),
                            SteelPriceTag(
                              device: 'THIS HANDSET',
                              kind: 'LOCK NOTICE',
                              balance: _remainingBalance,
                              leftNote: 'OVERDUE ${Steel.money(_overdueAmount)}',
                              rightNote: cleared ? 'BALANCE CLEAR' : 'PAYMENT DUE',
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              decoration: const BoxDecoration(
                                border: Border.symmetric(
                                  horizontal: BorderSide(color: Steel.line),
                                ),
                              ),
                              child: Column(
                                children: [
                                  SteelReceiptRow(
                                    label: 'OVERDUE',
                                    value: Steel.money(_overdueAmount),
                                    valueColor: Steel.error,
                                  ),
                                  SteelReceiptRow(
                                    label: 'BALANCE',
                                    value: Steel.money(_remainingBalance),
                                    valueColor: Steel.paper,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            SteelReleaseBlock(
                              cleared: cleared,
                              code: '',
                              withheldNote: 'The release code stays empty while a balance remains.',
                              clearedNote: 'Balance is zero. Enter the release code from the shop.',
                            ),
                            if (_customMessage != null && _customMessage!.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                'Message from the store',
                                style: TextStyle(
                                  fontFamily: Steel.fontFamily,
                                  color: Steel.paper,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _customMessage!,
                                style: const TextStyle(
                                  fontFamily: Steel.fontFamily,
                                  color: Steel.text,
                                  height: 1.45,
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Steel.panel,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(color: Steel.line),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'STORE CONTACT',
                                    style: TextStyle(
                                      fontFamily: Steel.fontFamily,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.3,
                                      color: Steel.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildContactRow(Icons.phone, 'Phone', _storePhone),
                                  const SizedBox(height: 12),
                                  _buildContactRow(Icons.location_on, 'Address', _storeAddress),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'If you have already made a payment, please wait a few minutes for verification.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: Steel.fontFamily,
                                fontSize: 12,
                                color: Steel.dim,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                      decoration: const BoxDecoration(
                        color: Color(0xFF14160F),
                        border: Border(top: BorderSide(color: Color(0x24EDF3DB))),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _navigateToPayment,
                              child: const Text('PAY NOW'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _makeEmergencyCall,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Steel.error,
                                side: const BorderSide(color: Steel.error),
                              ),
                              child: const Text('EMERGENCY CALL'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  /// Build contact information row
  Widget _buildContactRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: Steel.paper,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: Steel.fontFamily,
                  fontSize: 10,
                  letterSpacing: 1.1,
                  color: Steel.dim,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: Steel.fontFamily,
                  fontSize: 14,
                  color: Steel.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    // Restore system UI when leaving lock screen
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }
}
