import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/ticket_provider.dart';
import '../models/ticket.dart';

class PaymentScreen extends StatefulWidget {
  final Ticket ticket;
  final List<int> selectedNumbers;
  final String gameType;
  final double ticketPrice;

  const PaymentScreen({
    Key? key,
    required this.ticket,
    required this.selectedNumbers,
    required this.gameType,
    required this.ticketPrice,
  }) : super(key: key);

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedPaymentMethod = 'telebirr'; // Default selection
  }

  void _processPayment() async {
    if (_selectedPaymentMethod.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate payment processing
      await Future.delayed(Duration(seconds: 2));

      // In a real app, this would call the backend to process payment
      final ticketProvider = Provider.of<TicketProvider>(context, listen: false);
      
      // Add ticket to local provider (until backend integration)
      bool success = await ticketProvider.purchaseTicket(
        widget.ticket.copyWith(
          transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
        ),
      );

      if (success) {
        // Navigate to success screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => PaymentSuccessScreen(
              ticket: widget.ticket,
              paymentMethod: _selectedPaymentMethod,
            ),
          ),
        );
      } else {
        throw Exception('Failed to purchase ticket');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete Payment'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${widget.gameType} Ticket'),
                        Text('ETB ${widget.ticketPrice.toStringAsFixed(2)}'),
                      ],
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Numbers: ${widget.selectedNumbers.join(', ')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'ETB ${widget.ticketPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Payment methods
            Text(
              'Select Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            
            // Payment method options
            Container(
              height: 200,
              child: ListView(
                children: [
                  _buildPaymentOption(
                    'telebirr',
                    'TeleBirr',
                    'assets/images/telebirr_logo.png',
                    Icons.phone_android,
                  ),
                  SizedBox(height: 10),
                  _buildPaymentOption(
                    'cbe_birr',
                    'CBE Birr',
                    'assets/images/cbe_birr_logo.png',
                    Icons.account_balance,
                  ),
                  SizedBox(height: 10),
                  _buildPaymentOption(
                    'cash',
                    'Cash at Retailer',
                    'assets/images/cash_icon.png',
                    Icons.money,
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Pay button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _processPayment,
                icon: Icon(Icons.payment),
                label: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Pay ETB ${widget.ticketPrice.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 16),
                      ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    String value,
    String title,
    String logoAsset,
    IconData fallbackIcon,
  ) {
    return Card(
      child: RadioListTile<String>(
        title: Text(title),
        subtitle: Text('Secure payment via $title'),
        value: value,
        groupValue: _selectedPaymentMethod,
        onChanged: (String? newValue) {
          if (newValue != null) {
            setState(() {
              _selectedPaymentMethod = newValue;
            });
          }
        },
        secondary: Icon(fallbackIcon),
      ),
    );
  }
}

class PaymentSuccessScreen extends StatelessWidget {
  final Ticket ticket;
  final String paymentMethod;

  const PaymentSuccessScreen({
    Key? key,
    required this.ticket,
    required this.paymentMethod,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment Successful'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 100,
                color: Colors.green,
              ),
              SizedBox(height: 20),
              Text(
                'Payment Successful!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Your ticket has been purchased successfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 30),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Transaction Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Payment Method:'),
                          Text(paymentMethod.toUpperCase()),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Amount:'),
                          Text('ETB ${ticket.price.toStringAsFixed(2)}'),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Date:'),
                          Text('${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Time:'),
                          Text('${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // Navigate back to home screen
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => DefaultTabController(
                      length: 4,
                      child: Scaffold(
                        body: IndexedStack(
                          index: 0,
                          children: [
                            // Dashboard screen placeholder
                            Scaffold(
                              appBar: AppBar(title: Text('Edil Mobile')),
                              body: Center(child: Text('Dashboard Placeholder')),
                            ),
                            // Other screens would be here
                            Container(),
                            Container(),
                            Container(),
                          ],
                        ),
                        bottomNavigationBar: BottomNavigationBar(
                          items: [
                            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                            BottomNavigationBarItem(icon: Icon(Icons.confirmation_number), label: 'My Tickets'),
                            BottomNavigationBarItem(icon: Icon(Icons.numbers), label: 'Results'),
                            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
                          ],
                        ),
                      ),
                    )),
                    (route) => false,
                  );
                },
                child: Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}