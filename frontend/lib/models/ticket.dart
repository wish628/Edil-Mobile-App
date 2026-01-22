class Ticket {
  final String id;
  final String ticketNumber;
  final String userId;
  final String gameType;
  final List<String> numbers;
  final double price;
  final DateTime purchaseDate;
  final DateTime drawDate;
  final bool isWon;
  final double winAmount;
  final String status;
  final String transactionId;

  Ticket({
    required this.id,
    required this.ticketNumber,
    required this.userId,
    required this.gameType,
    required this.numbers,
    required this.price,
    required this.purchaseDate,
    required this.drawDate,
    required this.isWon,
    required this.winAmount,
    required this.status,
    required this.transactionId,
  });

  // Copy with method for creating updated instances
  Ticket copyWith({
    String? id,
    String? ticketNumber,
    String? userId,
    String? gameType,
    List<String>? numbers,
    double? price,
    DateTime? purchaseDate,
    DateTime? drawDate,
    bool? isWon,
    double? winAmount,
    String? status,
    String? transactionId,
  }) {
    return Ticket(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      userId: userId ?? this.userId,
      gameType: gameType ?? this.gameType,
      numbers: numbers ?? this.numbers,
      price: price ?? this.price,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      drawDate: drawDate ?? this.drawDate,
      isWon: isWon ?? this.isWon,
      winAmount: winAmount ?? this.winAmount,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  // Convert from JSON
  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] ?? '',
      ticketNumber: json['ticketNumber'] ?? json['ticket_number'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      gameType: json['gameType'] ?? json['game_type'] ?? '',
      numbers: List<String>.from(json['numbers'] ?? []),
      price: (json['price'] is int) ? (json['price'] as int).toDouble() : (json['price'] ?? 0.0),
      purchaseDate: DateTime.tryParse(json['purchaseDate'] ?? json['purchase_date'] ?? '') ?? DateTime.now(),
      drawDate: DateTime.tryParse(json['drawDate'] ?? json['draw_date'] ?? '') ?? DateTime.now(),
      isWon: json['isWon'] ?? json['is_won'] ?? false,
      winAmount: (json['winAmount'] is int) ? (json['winAmount'] as int).toDouble() : (json['winAmount'] ?? 0.0),
      status: json['status'] ?? 'active',
      transactionId: json['transactionId'] ?? json['transaction_id'] ?? '',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticketNumber': ticketNumber,
      'userId': userId,
      'gameType': gameType,
      'numbers': numbers,
      'price': price,
      'purchaseDate': purchaseDate.toIso8601String(),
      'drawDate': drawDate.toIso8601String(),
      'isWon': isWon,
      'winAmount': winAmount,
      'status': status,
      'transactionId': transactionId,
    };
  }
}