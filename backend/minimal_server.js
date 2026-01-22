// Minimal server to demonstrate backend structure
const http = require('http');
const url = require('url');
const fs = require('fs');

const hostname = '127.0.0.1';
const port = 5000;

const server = http.createServer((req, res) => {
  const parsedUrl = url.parse(req.url, true);
  const path = parsedUrl.pathname;

  // Set CORS headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Request-Method', '*');
  res.setHeader('Access-Control-Allow-Methods', 'OPTIONS, GET, POST, PUT, DELETE');
  res.setHeader('Access-Control-Allow-Headers', '*');

  if (req.method === 'OPTIONS') {
    res.writeHead(200);
    res.end();
    return;
  }

  if (req.method === 'GET' && path === '/health') {
    res.statusCode = 200;
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({ 
      status: 'OK', 
      message: 'Edil Mobile Backend is running!',
      timestamp: new Date().toISOString(),
      endpoints: [
        'GET /health',
        'POST /api/auth/register', 
        'POST /api/auth/login',
        'GET /api/tickets',
        'POST /api/tickets/purchase'
      ]
    }));
  } else if (req.method === 'POST' && path === '/api/auth/register') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        const data = JSON.parse(body);
        if (!data.fullName || !data.phoneNumber || !data.password) {
          res.statusCode = 400;
          res.setHeader('Content-Type', 'application/json');
          res.end(JSON.stringify({ error: 'Missing required fields' }));
          return;
        }
        
        res.statusCode = 201;
        res.setHeader('Content-Type', 'application/json');
        res.end(JSON.stringify({
          message: 'User registered successfully',
          user: {
            id: '123',
            fullName: data.fullName,
            phoneNumber: data.phoneNumber,
            email: data.email,
            createdAt: new Date().toISOString()
          },
          token: 'mock_jwt_token_for_demo'
        }));
      } catch (error) {
        res.statusCode = 400;
        res.setHeader('Content-Type', 'application/json');
        res.end(JSON.stringify({ error: 'Invalid JSON' }));
      }
    });
  } else if (req.method === 'POST' && path === '/api/auth/login') {
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });
    req.on('end', () => {
      try {
        const data = JSON.parse(body);
        if (!data.phoneNumber || !data.password) {
          res.statusCode = 400;
          res.setHeader('Content-Type', 'application/json');
          res.end(JSON.stringify({ error: 'Phone number and password required' }));
          return;
        }
        
        res.statusCode = 200;
        res.setHeader('Content-Type', 'application/json');
        res.end(JSON.stringify({
          message: 'Login successful',
          user: {
            id: '123',
            fullName: 'Demo User',
            phoneNumber: data.phoneNumber,
            createdAt: new Date().toISOString()
          },
          token: 'mock_jwt_token_for_demo'
        }));
      } catch (error) {
        res.statusCode = 400;
        res.setHeader('Content-Type', 'application/json');
        res.end(JSON.stringify({ error: 'Invalid JSON' }));
      }
    });
  } else if (req.method === 'GET' && path === '/api/tickets') {
    res.statusCode = 200;
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({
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
    }));
  } else {
    res.statusCode = 404;
    res.setHeader('Content-Type', 'application/json');
    res.end(JSON.stringify({ error: 'Endpoint not found' }));
  }
});

server.listen(port, hostname, () => {
  console.log(`Edil Mobile minimal server running at http://${hostname}:${port}/`);
  console.log(`Health check available at: http://${hostname}:${port}/health`);
});

module.exports = server;