import 'package:dio/dio.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // For Android emulator
  // For physical device, you might need to use your computer's IP address
  // static const String baseUrl = 'http://YOUR_COMPUTER_IP:5000/api';
  
  static late Dio _dio;

  static void initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: Duration(seconds: 30),
      receiveTimeout: Duration(seconds: 30),
      contentType: Headers.jsonContentType,
    ));

    // Add interceptors if needed
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  // Register a new user
  static Future<Map<String, dynamic>> register(
    String fullName,
    String phoneNumber,
    String? email,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'fullName': fullName,
          'phoneNumber': phoneNumber,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        return {
          'success': true,
          'user': response.data['user'],
          'token': response.data['token'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Registration failed',
      };
    }
  }

  // Login user
  static Future<Map<String, dynamic>> login(
    String phoneNumber,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'phoneNumber': phoneNumber,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': response.data['user'],
          'token': response.data['token'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Login failed',
      };
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getUserProfile(String token) async {
    try {
      final response = await _dio.get(
        '/auth/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': response.data['user'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to get user profile',
      };
    }
  }

  // Update user profile
  static Future<Map<String, dynamic>> updateUserProfile(
    String token, {
    String? fullName,
    String? email,
    DateTime? dateOfBirth,
    String? gender,
  }) async {
    try {
      final response = await _dio.put(
        '/auth/profile',
        data: {
          if (fullName != null) 'fullName': fullName,
          if (email != null) 'email': email,
          if (dateOfBirth != null) 'dateOfBirth': dateOfBirth.toIso8601String(),
          if (gender != null) 'gender': gender,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': response.data['user'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to update profile',
      };
    }
  }

  // Purchase a ticket
  static Future<Map<String, dynamic>> purchaseTicket(
    String gameType,
    List<String> numbers,
    double price,
    DateTime drawDate,
    String transactionId,
  ) async {
    String? token = await _getToken();
    if (token == null) {
      return {'success': false, 'message': 'User not authenticated'};
    }
    
    try {
      final response = await _dio.post(
        '/tickets/purchase',
        data: {
          'gameType': gameType,
          'numbers': numbers,
          'price': price,
          'drawDate': drawDate.toIso8601String(),
          'transactionId': transactionId,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 201) {
        return {
          'success': true,
          'ticket': response.data['ticket'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to purchase ticket',
      };
    }
  }

  // Get user's tickets
  static Future<Map<String, dynamic>> getUserTickets() async {
    String? token = await _getToken();
    if (token == null) {
      return {'success': false, 'message': 'User not authenticated'};
    }
    
    try {
      final response = await _dio.get(
        '/tickets',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'tickets': response.data['tickets'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to get tickets',
      };
    }
  }

  // Validate a ticket
  static Future<Map<String, dynamic>> validateTicket(String ticketNumber) async {
    try {
      final response = await _dio.post(
        '/tickets/validate',
        data: {'ticketNumber': ticketNumber},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'valid': response.data['valid'],
          'ticket': response.data['ticket'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to validate ticket',
      };
    }
  }

  // Claim winnings
  static Future<Map<String, dynamic>> claimWinnings(String ticketId) async {
    String? token = await _getToken();
    if (token == null) {
      return {'success': false, 'message': 'User not authenticated'};
    }
    
    try {
      final response = await _dio.post(
        '/tickets/claim/$ticketId',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to claim winnings',
      };
    }
  }

  // Get upcoming draws
  static Future<Map<String, dynamic>> getUpcomingDraws() async {
    try {
      final response = await _dio.get('/results/upcoming');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'draws': response.data['draws'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to get upcoming draws',
      };
    }
  }

  // Get latest results
  static Future<Map<String, dynamic>> getLatestResults() async {
    try {
      final response = await _dio.get('/results/latest');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'results': response.data['results'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to get latest results',
      };
    }
  }

  // Get payment methods
  static Future<Map<String, dynamic>> getPaymentMethods() async {
    try {
      final response = await _dio.get('/payments/methods');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'paymentMethods': response.data['paymentMethods'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to get payment methods',
      };
    }
  }

  // Initialize payment with TeleBirr
  static Future<Map<String, dynamic>> initTelebirrPayment(
    String amount,
    String orderId,
    String description,
  ) async {
    String? token = await _getToken();
    if (token == null) {
      return {'success': false, 'message': 'User not authenticated'};
    }
    
    try {
      final response = await _dio.post(
        '/payments/telebirr',
        data: {
          'amount': amount,
          'orderId': orderId,
          'description': description,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'paymentInfo': response.data['paymentInfo'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to initialize TeleBirr payment',
      };
    }
  }

  // Initialize payment with CBE Birr
  static Future<Map<String, dynamic>> initCBEBirrPayment(
    String amount,
    String orderId,
    String description,
  ) async {
    String? token = await _getToken();
    if (token == null) {
      return {'success': false, 'message': 'User not authenticated'};
    }
    
    try {
      final response = await _dio.post(
        '/payments/cbe-birr',
        data: {
          'amount': amount,
          'orderId': orderId,
          'description': description,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'paymentInfo': response.data['paymentInfo'],
        };
      } else {
        return {'success': false, 'message': response.data['error']};
      }
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['error'] ?? 'Failed to initialize CBE Birr payment',
      };
    }
  }

  // Helper method to get token from shared preferences
  static Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}