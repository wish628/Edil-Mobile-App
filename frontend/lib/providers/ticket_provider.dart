import 'package:flutter/foundation.dart';

import '../models/ticket.dart';
import '../services/api_service.dart';

class TicketProvider with ChangeNotifier {
  List<Ticket> _tickets = [];
  bool _isLoading = false;

  List<Ticket> get tickets => _tickets;
  bool get isLoading => _isLoading;

  int get totalTickets => _tickets.length;
  double get totalSpent => _tickets.fold(0, (sum, ticket) => sum + ticket.price);
  int get totalWins => _tickets.where((ticket) => ticket.isWon).length;

  TicketProvider() {
    fetchUserTickets();
  }

  // Fetch user's tickets from the API
  Future<void> fetchUserTickets() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.getUserTickets();
      if (response['success']) {
        _tickets = (response['tickets'] as List)
            .map((ticketJson) => Ticket.fromJson(ticketJson))
            .toList();
      }
    } catch (e) {
      print('Fetch tickets error: $e');
      _tickets = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Purchase a new ticket
  Future<bool> purchaseTicket(Ticket ticket) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.purchaseTicket(
        ticket.gameType,
        ticket.numbers,
        ticket.price,
        ticket.drawDate,
        ticket.transactionId,
      );

      if (response['success']) {
        // Add the new ticket to the list
        _tickets.insert(0, Ticket.fromJson(response['ticket']));
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Purchase ticket error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Validate a ticket
  Future<Map<String, dynamic>?> validateTicket(String ticketNumber) async {
    try {
      final response = await ApiService.validateTicket(ticketNumber);
      return response;
    } catch (e) {
      print('Validate ticket error: $e');
      return null;
    }
  }

  // Claim winnings for a ticket
  Future<bool> claimWinnings(String ticketId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.claimWinnings(ticketId);
      if (response['success']) {
        // Update the ticket in the list
        final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
        if (index != -1) {
          _tickets[index] = _tickets[index].copyWith(status: 'claimed');
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Claim winnings error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get upcoming draws
  Future<List<Map<String, dynamic>>?> getUpcomingDraws() async {
    try {
      final response = await ApiService.getUpcomingDraws();
      if (response['success']) {
        return List<Map<String, dynamic>>.from(response['draws']);
      }
      return null;
    } catch (e) {
      print('Get upcoming draws error: $e');
      return null;
    }
  }

  // Get latest lottery results
  Future<Map<String, dynamic>?> getLatestResults() async {
    try {
      final response = await ApiService.getLatestResults();
      return response;
    } catch (e) {
      print('Get latest results error: $e');
      return null;
    }
  }

  // Add ticket locally (for demo/testing purposes)
  void addTicketLocally(Ticket ticket) {
    _tickets.insert(0, ticket);
    notifyListeners();
  }

  // Clear all tickets (for testing)
  void clearTickets() {
    _tickets = [];
    notifyListeners();
  }
}