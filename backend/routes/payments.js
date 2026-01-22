const express = require('express');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Ticket = require('../models/Ticket');
const axios = require('axios');
const crypto = require('crypto');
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

// Process payment via TeleBirr
router.post('/telebirr', authenticateToken, [
  body('amount').isNumeric().withMessage('Amount must be a number'),
  body('orderId').notEmpty().withMessage('Order ID is required'),
  body('description').notEmpty().withMessage('Description is required')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { amount, orderId, description } = req.body;

    // Validate user exists
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    try {
      // Prepare TeleBirr payment request
      // Note: This is a simplified example - actual implementation would follow TeleBirr API specs
      const telebirrPayload = {
        appId: process.env.TELEBIRR_APP_ID,
        orderId: orderId,
        amount: parseFloat(amount).toFixed(2),
        currency: 'ETB',
        description: description,
        timestamp: new Date().toISOString(),
        callbackUrl: process.env.TELEBIRR_CALLBACK_URL,
        returnUrl: `${process.env.FRONTEND_URL}/payment-success`,
        customerPhone: user.phone_number,
        signType: 'SHA256WithRSA'
      };

      // Generate signature for TeleBirr (simplified)
      const dataToSign = `${telebirrPayload.appId}${telebirrPayload.orderId}${telebirrPayload.amount}${process.env.TELEBIRR_SECRET}`;
      telebirrPayload.sign = crypto.createHash('sha256').update(dataToSign).digest('hex');

      // Make request to TeleBirr API
      const response = await axios.post(
        `${process.env.TELEBIRR_API_BASE_URL}/payment/create`,
        telebirrPayload,
        {
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${process.env.TELEBIRR_API_KEY}`
          }
        }
      );

      res.status(200).json({
        message: 'TeleBirr payment initiated',
        paymentInfo: response.data,
        orderId: orderId
      });
    } catch (telebirrError) {
      console.error('TeleBirr payment error:', telebirrError.response?.data || telebirrError.message);
      res.status(500).json({ 
        error: 'Failed to initiate TeleBirr payment',
        details: telebirrError.response?.data?.message || telebirrError.message
      });
    }
  } catch (error) {
    console.error('Payment processing error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Process payment via CBE Birr
router.post('/cbe-birr', authenticateToken, [
  body('amount').isNumeric().withMessage('Amount must be a number'),
  body('orderId').notEmpty().withMessage('Order ID is required'),
  body('description').notEmpty().withMessage('Description is required')
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { amount, orderId, description } = req.body;

    // Validate user exists
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    try {
      // Prepare CBE Birr payment request
      // Note: This is a simplified example - actual implementation would follow CBE Birr API specs
      const cbeBirrPayload = {
        merchantId: process.env.CBE_BIRR_MERCHANT_ID,
        orderId: orderId,
        amount: parseFloat(amount),
        currency: 'ETB',
        description: description,
        customerPhone: user.phone_number,
        returnUrl: `${process.env.FRONTEND_URL}/payment-success`,
        callbackUrl: process.env.CBE_BIRR_CALLBACK_URL,
        timestamp: new Date().toISOString()
      };

      // Generate signature for CBE Birr (simplified)
      const dataToSign = `${cbeBirrPayload.merchantId}${cbeBirrPayload.orderId}${cbeBirrPayload.amount}${process.env.CBE_BIRR_SECRET}`;
      cbeBirrPayload.signature = crypto.createHash('sha256').update(dataToSign).digest('hex');

      // Make request to CBE Birr API
      const response = await axios.post(
        `${process.env.CBE_BIRR_API_BASE_URL}/payment/initiate`,
        cbeBirrPayload,
        {
          headers: {
            'Content-Type': 'application/json',
            'X-API-Key': process.env.CBE_BIRR_API_KEY
          }
        }
      );

      res.status(200).json({
        message: 'CBE Birr payment initiated',
        paymentInfo: response.data,
        orderId: orderId
      });
    } catch (cbeBirrError) {
      console.error('CBE Birr payment error:', cbeBirrError.response?.data || cbeBirrError.message);
      res.status(500).json({ 
        error: 'Failed to initiate CBE Birr payment',
        details: cbeBirrError.response?.data?.message || cbeBirrError.message
      });
    }
  } catch (error) {
    console.error('Payment processing error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Handle TeleBirr payment callback
router.post('/callback/telebirr', async (req, res) => {
  try {
    const { orderId, transactionId, status, amount, signature } = req.body;

    // Verify signature (simplified)
    const expectedSignature = crypto.createHash('sha256')
      .update(`${orderId}${transactionId}${status}${amount}${process.env.TELEBIRR_SECRET}`)
      .digest('hex');

    if (signature !== expectedSignature) {
      return res.status(400).json({ error: 'Invalid signature' });
    }

    // Process the payment result based on status
    if (status === 'SUCCESS') {
      // Update the related ticket purchase with the transaction ID
      // In a real implementation, you'd map the orderId to the ticket purchase
      console.log(`TeleBirr payment successful for order: ${orderId}, transaction: ${transactionId}`);

      // You would typically update the ticket record here
      // await Ticket.updateTransactionStatus(orderId, transactionId, 'completed');
    } else {
      console.log(`TeleBirr payment failed for order: ${orderId}, status: ${status}`);
      // Update ticket record as failed
      // await Ticket.updateTransactionStatus(orderId, null, 'failed');
    }

    // Send acknowledgment to TeleBirr
    res.status(200).json({ message: 'Callback received successfully' });
  } catch (error) {
    console.error('TeleBirr callback error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Handle CBE Birr payment callback
router.post('/callback/cbe-birr', async (req, res) => {
  try {
    const { orderId, transactionId, status, amount, signature } = req.body;

    // Verify signature (simplified)
    const expectedSignature = crypto.createHash('sha256')
      .update(`${orderId}${transactionId}${status}${amount}${process.env.CBE_BIRR_SECRET}`)
      .digest('hex');

    if (signature !== expectedSignature) {
      return res.status(400).json({ error: 'Invalid signature' });
    }

    // Process the payment result based on status
    if (status === 'COMPLETED') {
      // Update the related ticket purchase with the transaction ID
      console.log(`CBE Birr payment successful for order: ${orderId}, transaction: ${transactionId}`);

      // You would typically update the ticket record here
      // await Ticket.updateTransactionStatus(orderId, transactionId, 'completed');
    } else {
      console.log(`CBE Birr payment failed for order: ${orderId}, status: ${status}`);
      // Update ticket record as failed
      // await Ticket.updateTransactionStatus(orderId, null, 'failed');
    }

    // Send acknowledgment to CBE Birr
    res.status(200).json({ message: 'Callback received successfully' });
  } catch (error) {
    console.error('CBE Birr callback error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get payment methods available in Ethiopia
router.get('/methods', (req, res) => {
  res.status(200).json({
    paymentMethods: [
      {
        id: 'telebirr',
        name: 'TeleBirr',
        icon: 'telebirr-icon.png',
        enabled: !!process.env.TELEBIRR_API_KEY
      },
      {
        id: 'cbe-birr',
        name: 'CBE Birr',
        icon: 'cbe-birr-icon.png',
        enabled: !!process.env.CBE_BIRR_API_KEY
      }
    ]
  });
});

// Verify payment status
router.get('/verify/:transactionId', authenticateToken, async (req, res) => {
  try {
    const { transactionId } = req.params;

    // In a real implementation, you would query the payment gateway to verify the transaction
    // For now, we'll return a sample response
    
    // This is where you'd typically call the payment gateway's API to verify the transaction
    // const verificationResult = await verifyPaymentWithGateway(transactionId);
    
    res.status(200).json({
      transactionId,
      status: 'verified', // This would come from the payment gateway
      amount: 100.00, // This would come from the payment gateway
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    console.error('Verify payment error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;