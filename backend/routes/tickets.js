const express = require('express');
const jwt = require('jsonwebtoken');
const Ticket = require('../models/Ticket');
const User = require('../models/User');
const { body, validationResult } = require('express-validator');
const axios = require('axios');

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

// Purchase a new lottery ticket
router.post('/purchase', authenticateToken, [
  body('gameType').notEmpty().withMessage('Game type is required'),
  body('numbers').isArray({ min: 1 }).withMessage('At least one number is required'),
  body('price').isNumeric().withMessage('Price must be a number'),
  body('drawDate').isISO8601().withMessage('Valid draw date is required'),
  body('transactionId').notEmpty().withMessage('Transaction ID is required')
], async (req, res) => {
  try {
    // Validate request
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { gameType, numbers, price, drawDate, transactionId } = req.body;

    // Validate user exists
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    // Create new ticket
    const ticket = new Ticket(
      req.user.id,
      gameType,
      numbers,
      parseFloat(price),
      new Date(drawDate),
      transactionId
    );
    
    const newTicket = await ticket.save();

    res.status(201).json({
      message: 'Ticket purchased successfully',
      ticket: newTicket
    });
  } catch (error) {
    console.error('Purchase ticket error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get user's tickets
router.get('/', authenticateToken, async (req, res) => {
  try {
    const tickets = await Ticket.findByUserId(req.user.id);

    res.status(200).json({
      tickets
    });
  } catch (error) {
    console.error('Get tickets error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get specific ticket by ticket number
router.get('/:ticketNumber', authenticateToken, async (req, res) => {
  try {
    const { ticketNumber } = req.params;

    const ticket = await Ticket.findByTicketNumber(ticketNumber);
    if (!ticket) {
      return res.status(404).json({ error: 'Ticket not found' });
    }

    // Check if user owns this ticket
    if (ticket.user_id !== req.user.id) {
      return res.status(403).json({ error: 'Access denied' });
    }

    res.status(200).json({
      ticket
    });
  } catch (error) {
    console.error('Get ticket error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Validate ticket (for merchant/scanner use)
router.post('/validate', [
  body('ticketNumber').notEmpty().withMessage('Ticket number is required')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { ticketNumber } = req.body;

    const ticket = await Ticket.findByTicketNumber(ticketNumber);
    if (!ticket) {
      return res.status(404).json({ error: 'Ticket not found or invalid' });
    }

    // For validation purposes, return basic ticket info
    res.status(200).json({
      valid: true,
      ticket: {
        ticketNumber: ticket.ticket_number,
        userId: ticket.user_id,
        gameType: ticket.game_type,
        purchaseDate: ticket.purchase_date,
        drawDate: ticket.draw_date,
        isWon: ticket.is_won,
        winAmount: parseFloat(ticket.win_amount),
        status: ticket.status
      }
    });
  } catch (error) {
    console.error('Validate ticket error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Claim winnings
router.post('/claim/:ticketId', authenticateToken, async (req, res) => {
  try {
    const { ticketId } = req.params;

    // Find the ticket
    const ticket = await Ticket.findByTicketNumber(ticketId);
    if (!ticket) {
      return res.status(404).json({ error: 'Ticket not found' });
    }

    // Check if user owns this ticket
    if (ticket.user_id !== req.user.id) {
      return res.status(403).json({ error: 'Access denied' });
    }

    // Check if ticket is a winner
    if (!ticket.is_won || parseFloat(ticket.win_amount) <= 0) {
      return res.status(400).json({ error: 'Ticket is not a winner' });
    }

    // Check if ticket is already claimed
    if (ticket.status === 'claimed') {
      return res.status(400).json({ error: 'Ticket winnings already claimed' });
    }

    // Mark ticket as claimed
    await Ticket.markAsClaimed(ticket.id);

    res.status(200).json({
      message: 'Winnings claimed successfully',
      amount: parseFloat(ticket.win_amount)
    });
  } catch (error) {
    console.error('Claim winnings error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get upcoming draws
router.get('/upcoming-draws', async (req, res) => {
  try {
    // This would typically connect to the National Lottery Administration API
    // For now, we'll return sample data
    const upcomingDraws = [
      {
        gameType: '6/49',
        drawDate: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000), // 3 days from now
        estimatedJackpot: 500000,
        lastDateToBuy: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000) // 2 days from now
      },
      {
        gameType: 'Daily Jackpot',
        drawDate: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000), // Tomorrow
        estimatedJackpot: 100000,
        lastDateToBuy: new Date(Date.now() + 23 * 60 * 60 * 1000) // 23 hours from now
      }
    ];

    res.status(200).json({
      draws: upcomingDraws
    });
  } catch (error) {
    console.error('Upcoming draws error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;