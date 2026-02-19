import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApplePayModal extends StatefulWidget {
  final double amount;
  final VoidCallback onClose;
  final Function() onSuccess;

  const ApplePayModal({
    Key? key,
    required this.amount,
    required this.onClose,
    required this.onSuccess,
  }) : super(key: key);

  @override
  _ApplePayModalState createState() => _ApplePayModalState();
}

class _ApplePayModalState extends State<ApplePayModal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _status = 'idle';
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    )..forward();
  }

  void _handlePayment() async {
    setState(() => _status = 'processing');
    await Future.delayed(Duration(seconds: 1));
    setState(() => _status = 'success');
    await Future.delayed(Duration(seconds: 1));
    widget.onSuccess();
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(symbol: '$').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(begin: Offset(0, 1), end: Offset.zero).animate(_controller),
      child: FadeTransition(
        opacity: _controller,
        child: Container(
          margin: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.3),
          decoration: BoxDecoration(
            color: Colors.grey[850],
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1)))
          ),
          child: CupertinoAlertDialog(
        insetAnimationCurve: Curves.easeOutCubic,
        insetAnimationDuration: Duration(milliseconds: 300),
        content: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: Icon(CupertinoIcons.xmark, color: Colors.grey),
                  onPressed: widget.onClose,
                ),
              ],
            ),
            Text(
              'Apple Pay',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Confirm your payment',
              style: TextStyle(color: Colors.grey),
            ),
            Divider(color: Colors.white.withOpacity(0.1), height: 32),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Amount'),
                Text(
                  _formatCurrency(widget.amount),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 24),
            if (_status == 'idle')
              CupertinoButton.filled(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fingerprint, size: 28),
                    SizedBox(width: 12),
                    Text('Pay with Touch ID'),
                  ],
                ),
                onPressed: _handlePayment,
              ),
            if (_status == 'processing')
              Column(
                children: [
                  SizedBox(height: 24),
                  Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.blue, width: 2),
                        shape: BoxShape.circle
                      ),
                    ),
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      strokeWidth: 3,
                    ),
                    Icon(Icons.fingerprint, size: 32, color: Colors.blue)
                  ],
                ),
                  SizedBox(height: 16),
                  Text('Processing...'),
                ],
              ),
            if (_status == 'success')
              Column(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 48),
                  SizedBox(height: 16),
                  Text('Payment Successful!'),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}