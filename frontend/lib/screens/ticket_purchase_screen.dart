import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/ticket_provider.dart';
import '../models/ticket.dart';
import 'payment_screen.dart';

class TicketPurchaseScreen extends StatefulWidget {
  final String gameType;

  const TicketPurchaseScreen({Key? key, required this.gameType}) : super(key: key);

  @override
  _TicketPurchaseScreenState createState() => _TicketPurchaseScreenState();
}

class _TicketPurchaseScreenState extends State<TicketPurchaseScreen> {
  List<int> selectedNumbers = [];
  int maxNumbers = 6;
  int minNumber = 1;
  int maxNumber = 49;
  double ticketPrice = 10.0; // Default price
  DateTime? drawDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Set different parameters based on game type
    switch(widget.gameType.toLowerCase()) {
      case '6/49 lottO'.toLowerCase():
        maxNumbers = 6;
        maxNumber = 49;
        ticketPrice = 10.0;
        break;
      case 'daily jackpot'.toLowerCase():
        maxNumbers = 6;
        maxNumber = 45;
        ticketPrice = 5.0;
        break;
      case 'lucky 5'.toLowerCase():
        maxNumbers = 5;
        maxNumber = 35;
        ticketPrice = 5.0;
        break;
      default:
        maxNumbers = 6;
        maxNumber = 49;
        ticketPrice = 10.0;
    }
    
    // Set next draw date (typically next draw day)
    _setNextDrawDate();
  }

  void _setNextDrawDate() {
    // For demo purposes, set to next day
    drawDate = DateTime.now().add(Duration(days: 1));
  }

  void _selectNumber(int number) {
    setState(() {
      if (selectedNumbers.contains(number)) {
        selectedNumbers.remove(number);
      } else if (selectedNumbers.length < maxNumbers) {
        selectedNumbers.add(number);
      }
    });
  }

  void _quickPick() {
    setState(() {
      selectedNumbers.clear();
      while (selectedNumbers.length < maxNumbers) {
        int randomNum = (minNumber + (maxNumber * (DateTime.now().millisecond * 0.001)).floor()).clamp(minNumber, maxNumber);
        // Generate a proper random number
        randomNum = (DateTime.now().microsecondsSinceEpoch % maxNumber) + minNumber;
        if (!selectedNumbers.contains(randomNum)) {
          selectedNumbers.add(randomNum);
        }
      }
    });
  }

  void _clearSelection() {
    setState(() {
      selectedNumbers.clear();
    });
  }

  void _buyTicket() async {
    if (selectedNumbers.length != maxNumbers) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select exactly $maxNumbers numbers'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Navigate to payment screen with ticket details
      final ticket = Ticket(
        id: '',
        ticketNumber: '',
        userId: '',
        gameType: widget.gameType,
        numbers: selectedNumbers.map((e) => e.toString()).toList(),
        price: ticketPrice,
        purchaseDate: DateTime.now(),
        drawDate: drawDate!,
        isWon: false,
        winAmount: 0,
        status: 'pending',
        transactionId: '',
      );

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            ticket: ticket,
            selectedNumbers: selectedNumbers,
            gameType: widget.gameType,
            ticketPrice: ticketPrice,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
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
        title: Text('Play ${widget.gameType}'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Game info
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.gameType,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ETB ${ticketPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16),
                      SizedBox(width: 5),
                      Text(
                        'Next Draw: ${drawDate != null ? "${drawDate!.day}/${drawDate!.month}/${drawDate!.year}" : "Loading..."}',
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Select $maxNumbers numbers from $minNumber to $maxNumber',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 20),
          
          // Selected numbers
          Container(
            width: double.infinity,
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: selectedNumbers.map((number) {
                return Chip(
                  label: Text(number.toString()),
                  backgroundColor: Theme.of(context).primaryColor,
                  labelStyle: TextStyle(color: Colors.white),
                  deleteIconColor: Colors.white,
                  onDeleted: () => _selectNumber(number),
                );
              }).toList()..addAll([
                if (selectedNumbers.length < maxNumbers)
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        '?',
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
              ]),
            ),
          ),
          
          SizedBox(height: 20),
          
          // Numbers grid
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: maxNumber,
              itemBuilder: (context, index) {
                int number = index + 1;
                bool isSelected = selectedNumbers.contains(number);
                
                return GestureDetector(
                  onTap: () => _selectNumber(number),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? Theme.of(context).primaryColor 
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isSelected 
                            ? Theme.of(context).primaryColor 
                            : Colors.grey,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        number.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          SizedBox(height: 20),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _quickPick,
                  icon: Icon(Icons.auto_fix_high),
                  label: Text('Quick Pick'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _clearSelection,
                  icon: Icon(Icons.clear),
                  label: Text('Clear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 15),
          
          // Buy button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _buyTicket,
              icon: Icon(Icons.shopping_cart),
              label: _isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Buy Ticket - ETB ${ticketPrice.toStringAsFixed(2)}',
                      style: TextStyle(fontSize: 16),
                    ),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
