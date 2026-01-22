# Edil Mobile (ዕድል ሞባይል)

Ethiopian National Lottery Digital Partner Application

## Project Overview

Edil Mobile is a digital platform that enables Ethiopian citizens to purchase national lottery tickets through their mobile phones using local payment methods like TeleBirr and CBE Birr.

## Project Structure

```
EdilMobile/
├── backend/
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── services/
│   ├── utils/
│   ├── config/
│   ├── package.json
│   └── server.js
└── frontend/
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   ├── providers/
    │   ├── screens/
    │   ├── services/
    │   ├── theme/
    │   └── utils/
    ├── assets/
    ├── pubspec.yaml
    └── README.md
```

## Backend Setup

The backend is built with Node.js, Express, and PostgreSQL.

### Prerequisites
- Node.js v14 or higher
- PostgreSQL database

### Installation

1. Navigate to the backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create a `.env` file based on `.env.example`:
```bash
cp .env.example .env
```

4. Update the `.env` file with your configuration.

5. Start the server:
```bash
npm start
```

The server will run on `http://localhost:5000`.

## Frontend Setup

The frontend is built with Flutter for cross-platform mobile development.

### Prerequisites
- Flutter SDK
- Android Studio / Xcode for mobile emulators

### Installation

1. Navigate to the frontend directory:
```bash
cd frontend
```

2. Get dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
flutter run
```

## Features

### Authentication
- User registration with phone number
- Secure login system
- JWT-based authentication

### Lottery Functions
- Ticket purchasing
- Multiple game types (6/49, Daily Jackpot, Lucky 5)
- Ticket validation
- Result checking

### Payment Integration
- TeleBirr payment gateway
- CBE Birr payment gateway
- Secure transaction processing

### User Management
- Profile management
- Ticket history
- Winnings tracking

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register a new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/profile` - Get user profile
- `PUT /api/auth/profile` - Update user profile

### Tickets
- `POST /api/tickets/purchase` - Purchase a ticket
- `GET /api/tickets` - Get user's tickets
- `GET /api/tickets/:ticketNumber` - Get specific ticket
- `POST /api/tickets/validate` - Validate a ticket
- `POST /api/tickets/claim/:ticketId` - Claim winnings

### Results
- `GET /api/results/latest` - Get latest results
- `GET /api/results/by-date/:date` - Get results by date
- `GET /api/results/by-game/:gameType` - Get results by game type
- `GET /api/results/my-winnings` - Get user's winnings
- `GET /api/results/upcoming` - Get upcoming draws

### Payments
- `POST /api/payments/telebirr` - Process TeleBirr payment
- `POST /api/payments/cbe-birr` - Process CBE Birr payment
- `GET /api/payments/methods` - Get available payment methods

## Security Considerations

- All sensitive data is encrypted
- JWT tokens for authentication
- Input validation and sanitization
- Rate limiting to prevent abuse
- Secure payment processing

## Deployment

### Backend
The backend can be deployed to cloud platforms like AWS, Google Cloud, or Azure. Make sure to configure environment variables appropriately.

### Frontend
The Flutter app can be built for both Android and iOS platforms:

```bash
# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is licensed under the MIT License.

## Contact

For support or inquiries, please contact the development team.