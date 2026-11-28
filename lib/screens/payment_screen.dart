import 'package:flutter/material.dart';
import 'package:zaracfinance/services/payment_service.dart';
import 'package:zaracfinance/services/payment_api_service.dart';
import 'package:zaracfinance/services/database_helper.dart';
import 'package:zaracfinance/services/exceptions/api_exceptions.dart';
import 'package:zaracfinance/widgets/steel_theme.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({Key? key}) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  final DatabaseHelper _db = DatabaseHelper();
  
  String _selectedMethod = 'bank_transfer';
  final TextEditingController _amountController = TextEditingController();
  bool _isProcessing = false;
  double _remainingBalance = 0.0;
  double _nextPaymentAmount = 0.0;

  final List<Map<String, String>> _paymentMethods = [
    {'value': 'bank_transfer', 'label': 'Bank Transfer'},
    {'value': 'ussd', 'label': 'USSD'},
    {'value': 'card', 'label': 'Debit/Credit Card'},
    {'value': 'mobile_money', 'label': 'Mobile Money'},
  ];

  @override
  void initState() {
    super.initState();
    _loadPaymentInfo();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentInfo() async {
    try {
      final balanceConfig = await _db.getDeviceConfig('remaining_balance');
      if (balanceConfig != null) {
        setState(() {
          _remainingBalance = double.tryParse(balanceConfig.value) ?? 0.0;
        });
      }

      // Get next payment amount from upcoming payments
      final upcomingPayments = await _db.getUpcomingPayments();
      if (upcomingPayments.isNotEmpty) {
        setState(() {
          _nextPaymentAmount = upcomingPayments.first.amount;
          _amountController.text = _nextPaymentAmount.toStringAsFixed(2);
        });
      }
    } catch (e) {
      print('Error loading payment info: $e');
    }
  }

  Future<void> _processPayment() async {
    final amount = double.tryParse(_amountController.text);
    
    if (amount == null || amount <= 0) {
      _showErrorDialog('Please enter a valid payment amount');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final response = await _paymentService.processPayment(
        amount: amount,
        method: _selectedMethod,
      );

      setState(() {
        _isProcessing = false;
      });

      if (response.status == 'SUCCESS') {
        _showSuccessDialog(response);
      } else if (response.status == 'PENDING') {
        _showPendingDialog(response);
      }
    } on PaymentException catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorDialog(
        e.failureReason ?? 'Payment failed. Please try again.',
        canRetry: true,
      );
    } on NetworkException catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorDialog(
        'Network error. Your payment has been queued and will be processed when connection is restored.',
        canRetry: true,
      );
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showErrorDialog(
        'An error occurred: ${e.toString()}',
        canRetry: true,
      );
    }
  }

  void _showSuccessDialog(PaymentSubmissionResponse response) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Steel.ok, size: 32),
            SizedBox(width: 12),
            Text('Payment Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ₦${response.amount.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('Transaction ID: ${response.transactionId}'),
            const SizedBox(height: 8),
            if (response.newBalance != null)
              Text(
                'New Balance: ₦${response.newBalance!.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            if (response.message != null) ...[
              const SizedBox(height: 8),
              Text(response.message!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Return to previous screen
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPendingDialog(PaymentSubmissionResponse response) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.pending, color: Steel.paper, size: 32),
            SizedBox(width: 12),
            Text('Payment Pending'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your payment is being processed.'),
            const SizedBox(height: 8),
            Text('Transaction ID: ${response.transactionId}'),
            const SizedBox(height: 8),
            const Text('You will receive a confirmation once the payment is complete.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message, {bool canRetry = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error, color: Steel.error, size: 32),
            SizedBox(width: 12),
            Text('Payment Failed'),
          ],
        ),
        content: Text(message),
        actions: [
          if (canRetry)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _processPayment();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Steel.ink,
      appBar: AppBar(
        title: const Text('COLLECT'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'COUNTER · CASH IN',
              style: TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Collect payment',
              style: TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.text,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            SteelPriceTag(
              device: 'THIS HANDSET',
              kind: 'BALANCE',
              balance: _remainingBalance,
              leftNote: _nextPaymentAmount > 0
                  ? 'NEXT ${Steel.money(_nextPaymentAmount)}'
                  : 'NO INSTALMENT SET',
              rightNote: 'AMOUNT DUE',
            ),
            const SizedBox(height: 18),
            const Text(
              'AMOUNT COLLECTED (NGN)',
              style: TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontFamily: Steel.fontFamily,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Steel.text,
              ),
              decoration: InputDecoration(
                prefixText: 'NGN ',
                prefixStyle: const TextStyle(
                  fontFamily: Steel.fontFamily,
                  color: Steel.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                helperText: _nextPaymentAmount > 0
                    ? 'Next payment: ${Steel.money(_nextPaymentAmount)}'
                    : null,
                suffixIcon: _nextPaymentAmount > 0
                    ? IconButton(
                        icon: const Icon(Icons.refresh, color: Steel.paper),
                        onPressed: () {
                          _amountController.text = _nextPaymentAmount.toStringAsFixed(2);
                        },
                        tooltip: 'Use next payment amount',
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_nextPaymentAmount > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isProcessing
                          ? null
                          : () {
                              _amountController.text =
                                  _nextPaymentAmount.toStringAsFixed(2);
                            },
                      child: Text('INSTALMENT · ${Steel.amount(_nextPaymentAmount)}'),
                    ),
                  ),
                if (_nextPaymentAmount > 0 && _remainingBalance > 0)
                  const SizedBox(width: 8),
                if (_remainingBalance > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isProcessing
                          ? null
                          : () {
                              _amountController.text =
                                  _remainingBalance.toStringAsFixed(2);
                            },
                      child: Text('CLEAR · ${Steel.amount(_remainingBalance)}'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'PAYMENT METHOD',
              style: TextStyle(
                fontFamily: Steel.fontFamily,
                color: Steel.muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            ..._paymentMethods.map((method) {
              final selected = _selectedMethod == method['value'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: selected ? Steel.paper : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3),
                    side: BorderSide(color: selected ? Steel.paper : Steel.line),
                  ),
                  child: RadioListTile<String>(
                    title: Text(
                      method['label']!,
                      style: TextStyle(
                        fontFamily: Steel.fontFamily,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: selected ? Steel.onPaper : Steel.text,
                      ),
                    ),
                    value: method['value']!,
                    groupValue: _selectedMethod,
                    activeColor: Steel.onPaper,
                    onChanged: _isProcessing
                        ? null
                        : (value) {
                            setState(() {
                              _selectedMethod = value!;
                            });
                          },
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isProcessing ? null : _processPayment,
              child: _isProcessing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Steel.onPaper),
                      ),
                    )
                  : const Text('RECORD PAYMENT'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _isProcessing
                  ? null
                  : () {
                      Navigator.pushNamed(context, '/payment-history');
                    },
              child: const Text('VIEW PAYMENT HISTORY'),
            ),
          ],
        ),
      ),
    );
  }
}
