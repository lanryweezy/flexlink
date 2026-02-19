import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GooglePayModal extends StatefulWidget {
  final double amount;
  final VoidCallback onClose;
  final Function() onSuccess;

  const GooglePayModal({
    Key? key,
    required this.amount,
    required this.onClose,
    required this.onSuccess,
  }) : super(key: key);

  @override
  _GooglePayModalState createState() => _GooglePayModalState();
}

class _GooglePayModalState extends State<GooglePayModal> with SingleTickerProviderStateMixin {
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
    return NumberFormat.currency(symbol: '₦').format(amount);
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 5
              )
            ],
            backgroundBlendMode: BlendMode.overlay
          ),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey),
                      onPressed: widget.onClose,
                    ),
                  ],
                ),
                Text(
                  'Google Pay',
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
                ),
                SizedBox(height: 24),
                if (_status == 'idle')
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      primary: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      side: BorderSide(color: Colors.blue, width: 2),
                      shadowColor: Colors.blue.withOpacity(0.3),
                      elevation: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fingerprint, size: 28),
                        SizedBox(width: 12),
                        Text('Pay with Fingerprint'),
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