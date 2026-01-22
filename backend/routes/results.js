const express = require('express');
const jwt = require('jsonwebtoken');
const Ticket = require('../models/Ticket');
const axios = require('axios');
const { body, validationResult } = require('express-validator');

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

// Get latest lottery results
router.get('/latest', async (req, res) => {
  try {
    // In a real implementation, this would connect to the National Lottery Administration API
    // For now, we'll return sample data
    
    const latestResults = {
      drawDate: new Date(Date.now() - 24 * 60 * 60 * 1000), // Yesterday
      gameType: '6/49',
      winningNumbers: ['7', '12', '23', '31', '42', '49'],
      bonusBall: '15',
      totalPrizePool: 2500000,
      nextDrawDate: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000), // In 2 days
      nextEstimatedJackpot: 3000000
    };

    res.status(200).json({
      results: latestResults
    });
  } catch (error) {
    console.error('Latest results error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get results by date
router.get('/by-date/:date', async (req, res) => {
  try {
    const { date } = req.params;
    
    // Validate date format
    if (isNaN(Date.parse(date))) {
      return res.status(400).json({ error: 'Invalid date format' });
    }

    // In a real implementation, this would fetch from the National Lottery Administration API
    // For now, we'll return sample data based on the requested date
    
    const results = {
      drawDate: new Date(date),
      gameType: '6/49',
      winningNumbers: ['3', '11', '22', '33', '41', '48'], // Sample numbers
      bonusBall: '27',
      totalPrizePool: 2200000,
      winnersCount: {
        '6_matches': 1,
        '5_matches': 12,
        '4_matches': 245,
        '3_matches': 5120
      },
      prizeDistribution: {
        'jackpot': 1500000,
        'second_tier': 25000,
        'third_tier': 500,
        'fourth_tier': 50
      }
    };

    res.status(200).json({
      results
    });
  } catch (error) {
    console.error('Results by date error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get results by game type
router.get('/by-game/:gameType', [
  // Validation would be added here
], async (req, res) => {
  try {
    const { gameType } = req.params;
    
    // Validate game type
    const validGameTypes = ['6/49', 'daily-jackpot', 'lucky-5'];
    if (!validGameTypes.includes(gameType)) {
      return res.status(400).json({ error: 'Invalid game type' });
    }

    // In a real implementation, this would fetch from the National Lottery Administration API
    // For now, we'll return sample data
    
    const results = {
      gameType,
      recentDraws: [
        {
          drawDate: new Date(Date.now() - 24 * 60 * 60 * 1000), // Yesterday
          winningNumbers: ['5', '14', '22', '31', '42', '47'],
          bonusBall: '11',
          jackpot: 1800000
        },
        {
          drawDate: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000), // 2 days ago
          winningNumbers: ['2', '17', '28', '33', '41', '45'],
          bonusBall: '8',
          jackpot: 2100000
        },
        {
          drawDate: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000), // 3 days ago
          winningNumbers: ['1', '12', '23', '34', '40', '49'],
          bonusBall: '19',
          jackpot: 1950000
        }
      ]
    };

    res.status(200).json({
      results
    });
  } catch (error) {
    console.error('Results by game type error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get user's winning tickets
router.get('/my-winnings', authenticateToken, async (req, res) => {
  try {
    // Find all tickets for the user that are winners
    const userTickets = await Ticket.findByUserId(req.user.id);
    const winningTickets = userTickets.filter(ticket => ticket.is_won);
    
    // Calculate total winnings
    const totalWinnings = winningTickets.reduce((sum, ticket) => sum + parseFloat(ticket.win_amount), 0);

    res.status(200).json({
      totalWinnings,
      winningTickets,
      count: winningTickets.length
    });
  } catch (error) {
    console.error('My winnings error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get upcoming draws
router.get('/upcoming', async (req, res) => {
  try {
    // In a real implementation, this would connect to the National Lottery Administration API
    // For now, we'll return sample data
    
    const upcomingDraws = [
      {
        gameType: '6/49',
        drawDate: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000), // In 2 days
        estimatedJackpot: 2800000,
        lastDateToBuy: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000), // In 1 day
        daysUntilDraw: 2
      },
      {
        gameType: 'Daily Jackpot',
        drawDate: new Date(Date.now() + 24 * 60 * 60 * 1000), // Tomorrow
        estimatedJackpot: 120000,
        lastDateToBuy: new Date(Date.now() + 23 * 60 * 60 * 1000), // In 23 hours
        daysUntilDraw: 1
      },
      {
        gameType: 'Lucky 5',
        drawDate: new Date(Date.now() + 48 * 60 * 60 * 1000), // In 2 days
        estimatedJackpot: 85000,
        lastDateToBuy: new Date(Date.now() + 47 * 60 * 60 * 1000), // In 47 hours
        daysUntilDraw: 2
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

// Manually trigger a draw (admin function)
router.post('/trigger-draw', [
  body('gameType').notEmpty().withMessage('Game type is required'),
  body('drawDate').isISO8601().withMessage('Valid draw date is required')
], async (req, res) => {
  try {
    // NOTE: This would typically require admin authentication
    // For this example, we'll skip the admin check
    
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { gameType, drawDate } = req.body;

    // Generate random winning numbers based on game type
    let winningNumbers = [];
    let bonusBall = null;
    
    if (gameType === '6/49') {
      // Generate 6 unique numbers between 1-49
      winningNumbers = [];
      while (winningNumbers.length < 6) {
        const num = Math.floor(Math.random() * 49) + 1;
        if (!winningNumbers.includes(num)) {
          winningNumbers.push(num.toString());
        }
      }
      winningNumbers.sort((a, b) => parseInt(a) - parseInt(b));
      
      // Bonus ball (separate from main numbers)
      let bonusNum;
      do {
        bonusNum = Math.floor(Math.random() * 49) + 1;
      } while (winningNumbers.includes(bonusNum.toString()));
      bonusBall = bonusNum.toString();
    } else if (gameType === 'daily-jackpot') {
      // Example for different game type
      winningNumbers = [];
      while (winningNumbers.length < 6) {
        const num = Math.floor(Math.random() * 45) + 1;
        if (!winningNumbers.includes(num)) {
          winningNumbers.push(num.toString());
        }
      }
      winningNumbers.sort((a, b) => parseInt(a) - parseInt(b));
    }

    // Find all active tickets for this draw
    const activeTickets = await Ticket.getActiveTicketsForDraw(new Date(drawDate));
    
    // Determine winners based on matching numbers
    // This is simplified logic - actual lottery algorithms would be more complex
    const winners = [];
    for (const ticket of activeTickets) {
      const ticketNumbers = ticket.numbers.map(n => parseInt(n));
      const winningNums = winningNumbers.map(n => parseInt(n));
      
      // Count matches
      const matches = ticketNumbers.filter(num => winningNums.includes(num)).length;
      
      // Determine if ticket won (simplified)
      if (matches >= 3) { // 3+ matches could be a winner
        let winAmount = 0;
        
        if (matches === 6) {
          winAmount = 100000; // Jackpot amount
        } else if (matches === 5) {
          winAmount = 5000;
        } else if (matches === 4) {
          winAmount = 500;
        } else if (matches === 3) {
          winAmount = 50;
        }
        
        // Update ticket result in database
        await Ticket.updateTicketResult(ticket.id, true, winAmount);
        
        winners.push({
          ticketId: ticket.id,
          userId: ticket.user_id,
          ticketNumber: ticket.ticket_number,
          matches,
          winAmount
        });
      } else {
        // Mark as not won
        await Ticket.updateTicketResult(ticket.id, false, 0);
      }
    }

    res.status(200).json({
      message: 'Draw completed successfully',
      draw: {
        gameType,
        drawDate,
        winningNumbers,
        bonusBall,
        totalWinners: winners.length,
        winners
      }
    });
  } catch (error) {
    console.error('Trigger draw error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;