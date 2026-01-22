// Lottery Ticket model
const db = require('../config/db');
const crypto = require('crypto');

// Create tickets table if it doesn't exist
const createTableQuery = `
  CREATE TABLE IF NOT EXISTS tickets (
    id SERIAL PRIMARY KEY,
    ticket_number VARCHAR(50) UNIQUE NOT NULL,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    game_type VARCHAR(50) NOT NULL,
    numbers TEXT[], -- Array of selected numbers
    price DECIMAL(10, 2) NOT NULL,
    purchase_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    draw_date TIMESTAMP WITH TIME ZONE,
    is_won BOOLEAN DEFAULT FALSE,
    win_amount DECIMAL(12, 2) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active', -- active, claimed, expired
    transaction_id VARCHAR(100),
    qr_code_data TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
  );
`;

db.query(createTableQuery)
  .then(() => console.log('Tickets table created or already exists'))
  .catch(err => console.error('Error creating tickets table:', err));

class Ticket {
  constructor(userId, gameType, numbers, price, drawDate, transactionId) {
    this.userId = userId;
    this.gameType = gameType;
    this.numbers = numbers;
    this.price = price;
    this.drawDate = drawDate;
    this.transactionId = transactionId;
    this.ticketNumber = this.generateTicketNumber();
    this.qrCodeData = this.generateQRCodeData();
  }

  // Generate unique ticket number
  generateTicketNumber() {
    const prefix = 'EDIL'; // Edil Mobile prefix
    const timestamp = Date.now().toString();
    const randomPart = Math.random().toString(36).substring(2, 8).toUpperCase();
    return `${prefix}${timestamp}${randomPart}`;
  }

  // Generate QR code data for ticket validation
  generateQRCodeData() {
    const data = {
      ticketNumber: this.ticketNumber,
      userId: this.userId,
      gameType: this.gameType,
      purchaseDate: new Date().toISOString(),
      numbers: this.numbers
    };
    return Buffer.from(JSON.stringify(data)).toString('base64');
  }

  // Save ticket to database
  async save() {
    const query = `
      INSERT INTO tickets 
      (ticket_number, user_id, game_type, numbers, price, draw_date, transaction_id, qr_code_data)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
      RETURNING id, ticket_number, user_id, game_type, numbers, price, purchase_date, draw_date, status
    `;
    const values = [
      this.ticketNumber,
      this.userId,
      this.gameType,
      `{${this.numbers.join(',')}}`, // PostgreSQL array format
      this.price,
      this.drawDate,
      this.transactionId,
      this.qrCodeData
    ];

    const result = await db.query(query, values);
    return result.rows[0];
  }

  // Find ticket by ticket number
  static async findByTicketNumber(ticketNumber) {
    const query = 'SELECT * FROM tickets WHERE ticket_number = $1';
    const result = await db.query(query, [ticketNumber]);
    return result.rows[0];
  }

  // Find tickets by user ID
  static async findByUserId(userId) {
    const query = `
      SELECT t.*, u.full_name, u.phone_number 
      FROM tickets t
      JOIN users u ON t.user_id = u.id
      WHERE t.user_id = $1
      ORDER BY t.purchase_date DESC
    `;
    const result = await db.query(query, [userId]);
    return result.rows;
  }

  // Update ticket status after draw
  static async updateTicketResult(ticketId, isWon, winAmount, status = 'active') {
    const query = `
      UPDATE tickets 
      SET is_won = $1, win_amount = $2, status = $3, updated_at = CURRENT_TIMESTAMP 
      WHERE id = $4
    `;
    await db.query(query, [isWon, winAmount, status, ticketId]);
  }

  // Mark ticket as claimed
  static async markAsClaimed(ticketId) {
    const query = `
      UPDATE tickets 
      SET status = 'claimed', updated_at = CURRENT_TIMESTAMP 
      WHERE id = $1 AND is_won = true
    `;
    await db.query(query, [ticketId]);
  }

  // Get all active tickets for a draw date
  static async getActiveTicketsForDraw(drawDate) {
    const query = `
      SELECT t.*, u.phone_number, u.email
      FROM tickets t
      JOIN users u ON t.user_id = u.id
      WHERE t.draw_date = $1 AND t.status = 'active'
    `;
    const result = await db.query(query, [drawDate]);
    return result.rows;
  }

  // Get winning tickets for a draw
  static async getWinningTickets(drawDate, winningNumbers) {
    const query = `
      SELECT *
      FROM tickets
      WHERE draw_date = $1 AND status = 'active'
    `;
    const result = await db.query(query, [drawDate]);
    return result.rows.filter(ticket => {
      // Logic to determine if ticket won based on game type and winning numbers
      // This would be implemented based on specific lottery game rules
      return this.checkWinning(ticket, winningNumbers);
    });
  }

  // Check if a ticket is a winner (simplified logic)
  static checkWinning(ticket, winningNumbers) {
    // This is a simplified version - actual implementation would depend on specific lottery rules
    // For example, in a 6/49 game, we'd check how many numbers match
    if (ticket.gameType === '6/49') {
      const ticketNums = ticket.numbers.map(n => parseInt(n));
      const winningNums = winningNumbers.map(n => parseInt(n));
      
      // Count matches
      const matches = ticketNums.filter(num => winningNums.includes(num)).length;
      return matches >= 3; // 3+ matches could be a winner depending on prize tier
    }
    
    // Other game types would have different logic
    return false;
  }
}

module.exports = Ticket;