class Constants {
  // App-related constants
  static const String appName = 'Edil Mobile';
  static const String appVersion = '1.0.0';
  
  // API endpoints
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // For Android emulator
  
  // Shared preferences keys
  static const String tokenKey = 'token';
  static const String userDataKey = 'userData';
  static const String isLoggedInKey = 'isLoggedIn';
  
  // Game types
  static const List<String> gameTypes = [
    '6/49 Lotto',
    'Daily Jackpot',
    'Lucky 5',
    'Quick Pick',
  ];
  
  // Default ticket prices
  static const Map<String, double> ticketPrices = {
    '6/49 Lotto': 10.0,
    'Daily Jackpot': 5.0,
    'Lucky 5': 5.0,
    'Quick Pick': 10.0,
  };
  
  // Number ranges for different games
  static const Map<String, Map<String, int>> gameRanges = {
    '6/49 Lotto': {
      'min': 1,
      'max': 49,
      'count': 6,
    },
    'Daily Jackpot': {
      'min': 1,
      'max': 45,
      'count': 6,
    },
    'Lucky 5': {
      'min': 1,
      'max': 35,
      'count': 5,
    },
  };
  
  // Payment methods
  static const List<String> paymentMethods = [
    'telebirr',
    'cbe_birr',
    'cash',
  ];
  
  // Colors for Ethiopian-themed UI
  static const Color ethiopianBlue = Color(0xFF1565C0);
  static const Color ethiopianGreen = Color(0xFF388E3C);
  static const Color ethiopianYellow = Color(0xFFFFD600);
  static const Color ethiopianRed = Color(0xFFD32F2F);
  
  // Validation patterns
  static const String phoneNumberPattern = r'^(\+251|0)?9\d{8}$';
  static const String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  
  // Messages
  static const String welcomeMessage = 'Welcome to Edil Mobile!';
  static const String appSlogan = 'የኢትዮጵያ ህዝብ ብር - Your Gateway to Ethiopian Lottery';
}