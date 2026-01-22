# Edil Mobile API Testing Guide

## Backend Server Status
The backend server is running on port 5000 and provides the following API endpoints:

### 1. Health Check
- **Endpoint**: `GET /health`
- **Purpose**: Verify server is running
- **Response**: Status OK with timestamp

### 2. Authentication Endpoints
- **Register**: `POST /api/auth/register`
  - Required fields: fullName, phoneNumber, password
  - Returns: User object and JWT token
- **Login**: `POST /api/auth/login`
  - Required fields: phoneNumber, password
  - Returns: User object and JWT token
- **Profile**: `GET /api/auth/profile`
  - Requires JWT token in header
  - Returns: User profile information

### 3. Ticket Management
- **Get Tickets**: `GET /api/tickets`
  - Returns: List of user's tickets
- **Purchase Ticket**: `POST /api/tickets/purchase`
  - Requires: gameType, numbers, price, drawDate, transactionId
  - Returns: Purchased ticket information

### 4. Payment Integration
- **TeleBirr**: `POST /api/payments/telebirr`
- **CBE Birr**: `POST /api/payments/cbe-birr`
- **Payment Methods**: `GET /api/payments/methods`

### 5. Results
- **Latest Results**: `GET /api/results/latest`
- **Upcoming Draws**: `GET /api/results/upcoming`

## Frontend Application

The Flutter mobile application includes:

### Screens
1. **Splash Screen** - Initial loading screen
2. **Login Screen** - User authentication
3. **Registration Screen** - New user signup
4. **Home/Dashboard** - Main application screen
5. **Ticket Purchase** - Buy lottery tickets
6. **My Tickets** - View purchased tickets
7. **Results** - Check lottery results
8. **Profile** - User profile management

### Features Implemented
- User authentication (login/register)
- Ticket purchasing system
- Multiple game types (6/49, Daily Jackpot, Lucky 5)
- Payment processing (TeleBirr, CBE Birr)
- Ticket validation
- Result checking
- User profile management

### Models
- User model for authentication
- Ticket model for lottery tickets

### Providers
- AuthProvider for authentication state
- TicketProvider for ticket management

### Services
- ApiService for API communication
- Secure token storage using shared_preferences

## Tech Stack Summary

### Backend
- Node.js with Express.js
- PostgreSQL for database
- JWT for authentication
- Security middleware (helmet, CORS, rate limiting)

### Frontend
- Flutter framework
- Provider for state management
- Dio for HTTP requests
- Shared preferences for local storage

## Project Status

✅ **Completed Components:**
- Backend server structure
- Database models (User, Ticket)
- Authentication system
- API routes for all major functions
- Frontend screens and navigation
- State management
- Payment gateway integration structure
- Security implementation

🔄 **Ready for:**
- Database integration
- Payment gateway connection
- National Lottery Administration API integration
- Testing and deployment

## Next Steps

1. Connect to PostgreSQL database
2. Integrate with TeleBirr and CBE Birr APIs
3. Connect to National Lottery Administration API
4. Complete payment processing functionality
5. Conduct security testing
6. Perform integration testing
7. Prepare for deployment