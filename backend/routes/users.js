const express = require('express');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Ticket = require('../models/Ticket');

const router = express.Router();

// Middleware to verify JWT token
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = user;
    next();
  });
};

// Get user statistics
router.get('/stats', authenticateToken, async (req, res) => {
  try {
    // Get user's ticket statistics
    const userTickets = await Ticket.findByUserId(req.user.id);
    
    const stats = {
      totalTickets: userTickets.length,
      totalSpent: userTickets.reduce((sum, ticket) => sum + parseFloat(ticket.price), 0),
      totalWins: userTickets.filter(ticket => ticket.is_won).length,
      totalWinnings: userTickets
        .filter(ticket => ticket.is_won)
        .reduce((sum, ticket) => sum + parseFloat(ticket.win_amount), 0),
      favoriteGame: getFavoriteGame(userTickets),
      recentActivity: getRecentActivity(userTickets)
    };

    res.status(200).json({
      stats
    });
  } catch (error) {
    console.error('User stats error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Helper function to determine favorite game
function getFavoriteGame(tickets) {
  if (tickets.length === 0) return 'None';

  const gameCounts = {};
  tickets.forEach(ticket => {
    gameCounts[ticket.game_type] = (gameCounts[ticket.game_type] || 0) + 1;
  });

  return Object.keys(gameCounts).reduce((a, b) => 
    gameCounts[a] > gameCounts[b] ? a : b
  );
}

// Helper function to get recent activity
function getRecentActivity(tickets) {
  const sortedTickets = [...tickets].sort((a, b) => 
    new Date(b.purchase_date) - new Date(a.purchase_date)
  );
  
  return sortedTickets.slice(0, 5).map(ticket => ({
    ticketNumber: ticket.ticket_number,
    gameType: ticket.game_type,
    purchaseDate: ticket.purchase_date,
    price: parseFloat(ticket.price),
    isWinner: ticket.is_won
  }));
}

// Get user's transaction history
router.get('/transactions', authenticateToken, async (req, res) => {
  try {
    const userTickets = await Ticket.findByUserId(req.user.id);
    
    // Sort by purchase date (most recent first)
    const sortedTickets = userTickets.sort((a, b) => 
      new Date(b.purchase_date) - new Date(a.purchase_date)
    );

    const transactions = sortedTickets.map(ticket => ({
      id: ticket.id,
      ticketNumber: ticket.ticket_number,
      gameType: ticket.game_type,
      numbers: ticket.numbers,
      price: parseFloat(ticket.price),
      purchaseDate: ticket.purchase_date,
      drawDate: ticket.draw_date,
      isWinner: ticket.is_won,
      winAmount: parseFloat(ticket.win_amount),
      status: ticket.status,
      transactionId: ticket.transaction_id
    }));

    res.status(200).json({
      transactions,
      totalCount: transactions.length
    });
  } catch (error) {
    console.error('User transactions error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;