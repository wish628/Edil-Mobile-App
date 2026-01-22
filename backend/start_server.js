// Simple test server to verify the backend structure
const express = require('express');
const app = express();
const port = 5000;

// Simple middleware
app.use(express.json());

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ 
    status: 'OK', 
    message: 'Edil Mobile Backend is running!',
    timestamp: new Date().toISOString()
  });
});

// Test user registration endpoint
app.post('/api/auth/register', (req, res) => {
  const { fullName, phoneNumber, email, password } = req.body;
  
  // Simple validation
  if (!fullName || !phoneNumber || !password) {
    return res.status(400).json({ 
      error: 'Missing required fields' 
    });
  }
  
  // Mock successful registration
  res.status(201).json({
    message: 'User registered successfully',
    user: {
      id: '123',
      fullName,
      phoneNumber,
      email,
      createdAt: new Date().toISOString()
    },
    token: 'mock_jwt_token_here'
  });
});

// Test login endpoint
app.post('/api/auth/login', (req, res) => {
  const { phoneNumber, password } = req.body;
  
  if (!phoneNumber || !password) {
    return res.status(400).json({ 
      error: 'Phone number and password required' 
    });
  }
  
  // Mock successful login
  res.status(200).json({
    message: 'Login successful',
    user: {
      id: '123',
      fullName: 'Test User',
      phoneNumber,
      createdAt: new Date().toISOString()
    },
    token: 'mock_jwt_token_here'
  });
});

// Test tickets endpoint
app.get('/api/tickets', (req, res) => {
  // Mock tickets data
  res.status(200).json({
    tickets: [
      {
        id: '1',
        ticketNumber: 'EDIL123456789',
        gameType: '6/49 Lotto',
        numbers: ['7', '12', '23', '31', '42', '49'],
        price: 10.0,
        purchaseDate: new Date().toISOString(),
        drawDate: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000).toISOString(),
        isWon: false,
        status: 'active'
      }
    ]
  });
});

// Start server
app.listen(port, () => {
  console.log(`Edil Mobile test server running on port ${port}`);
  console.log(`Health check available at: http://localhost:${port}/health`);
});

module.exports = app;