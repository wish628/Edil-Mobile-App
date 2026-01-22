import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LottoResultsScreen extends StatefulWidget {
  @override
  _LottoResultsScreenState createState() => _LottoResultsScreenState();
}

class _LottoResultsScreenState extends State<LottoResultsScreen> {
  int _selectedIndex = 0;
  final List<String> _tabs = ['Latest', 'Past Draws', 'Upcoming'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lottery Results'),
      ),
      body: Column(
        children: [
          // Tab selector
          Container(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _tabs.length,
              separatorBuilder: (context, index) => SizedBox(width: 10),
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedIndex == index
                          ? Theme.of(context).primaryColor
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        _tabs[index],
                        style: TextStyle(
                          color: _selectedIndex == index
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 10),
          
          Expanded(
            child: _selectedIndex == 0
                ? LatestResultsView()
                : _selectedIndex == 1
                    ? PastDrawsView()
                    : UpcomingDrawsView(),
          ),
        ],
      ),
    );
  }
}

class LatestResultsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Mock data for latest results
    final latestResult = {
      'gameType': '6/49 Lotto',
      'drawDate': DateTime.now().subtract(Duration(days: 1)),
      'winningNumbers': ['7', '12', '23', '31', '42', '49'],
      'bonusBall': '15',
      'jackpot': 2500000,
      'nextDrawDate': DateTime.now().add(Duration(days: 2)),
      'nextJackpot': 3000000,
    };

    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                        'Latest Draw',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'RESULTS',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Text(
                    DateFormat('dd MMM yyyy').format(latestResult['drawDate']),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Winning Numbers',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: latestResult['winningNumbers']
                        .map<Widget>((number) => _buildNumberChip(number, false))
                        .toList()
                      ..add(_buildNumberChip(latestResult['bonusBall'], true)),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jackpot',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'ETB ${NumberFormat('#,###,###').format(latestResult['jackpot'])}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next Draw',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Date: ${DateFormat('dd MMM yyyy').format(latestResult['nextDrawDate'])}',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Estimated Jackpot',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'ETB ${NumberFormat('#,###,###').format(latestResult['nextJackpot'])}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to ticket purchase
                      Navigator.of(context).pushNamed('/ticket-purchase');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    ),
                    child: Text('Buy Ticket'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberChip(String number, bool isBonus) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isBonus ? Colors.orange : Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isBonus ? Colors.orange.shade700 : Theme.of(context).primaryColorDark,
        ),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class PastDrawsView extends StatelessWidget {
  // Mock data for past draws
  final List<Map<String, dynamic>> pastDraws = [
    {
      'gameType': '6/49 Lotto',
      'drawDate': DateTime.now().subtract(Duration(days: 8)),
      'winningNumbers': ['3', '11', '22', '33', '41', '48'],
      'bonusBall': '27',
      'jackpot': 2200000,
    },
    {
      'gameType': '6/49 Lotto',
      'drawDate': DateTime.now().subtract(Duration(days: 15)),
      'winningNumbers': ['2', '17', '28', '33', '41', '45'],
      'bonusBall': '8',
      'jackpot': 2100000,
    },
    {
      'gameType': '6/49 Lotto',
      'drawDate': DateTime.now().subtract(Duration(days: 22)),
      'winningNumbers': ['1', '12', '23', '34', '40', '49'],
      'bonusBall': '19',
      'jackpot': 1950000,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Past Draws',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 15),
          Expanded(
            child: ListView.builder(
              itemCount: pastDraws.length,
              itemBuilder: (context, index) {
                final draw = pastDraws[index];
                return Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              draw['gameType'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy').format(draw['drawDate']),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Winning Numbers',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 6.0,
                          runSpacing: 6.0,
                          children: draw['winningNumbers']
                              .map<Widget>((number) => _buildSmallNumberChip(number, false))
                              .toList()
                            ..add(_buildSmallNumberChip(draw['bonusBall'], true)),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Jackpot:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              'ETB ${NumberFormat('#,###,###').format(draw['jackpot'])}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallNumberChip(String number, bool isBonus) {
    return Container(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        color: isBonus ? Colors.orange : Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(17.5),
        border: Border.all(
          color: isBonus ? Colors.orange.shade700 : Theme.of(context).primaryColorDark,
        ),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class UpcomingDrawsView extends StatelessWidget {
  // Mock data for upcoming draws
  final List<Map<String, dynamic>> upcomingDraws = [
    {
      'gameType': '6/49 Lotto',
      'drawDate': DateTime.now().add(Duration(days: 2)),
      'estimatedJackpot': 2800000,
      'daysUntil': 2,
    },
    {
      'gameType': 'Daily Jackpot',
      'drawDate': DateTime.now().add(Duration(days: 1)),
      'estimatedJackpot': 120000,
      'daysUntil': 1,
    },
    {
      'gameType': 'Lucky 5',
      'drawDate': DateTime.now().add(Duration(days: 3)),
      'estimatedJackpot': 85000,
      'daysUntil': 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upcoming Draws',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 15),
          Expanded(
            child: ListView.builder(
              itemCount: upcomingDraws.length,
              itemBuilder: (context, index) {
                final draw = upcomingDraws[index];
                return Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              draw['gameType'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                '${draw['daysUntil']} day${draw['daysUntil'] != 1 ? 's' : ''}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 5),
                            Text(
                              DateFormat('dd MMM yyyy').format(draw['drawDate']),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Est. Jackpot:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              'ETB ${NumberFormat('#,###,###').format(draw['estimatedJackpot'])}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Navigate to ticket purchase for this game
                              Navigator.of(context).pushNamed('/ticket-purchase');
                            },
                            icon: Icon(Icons.shopping_cart),
                            label: Text('Buy Ticket'),
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}