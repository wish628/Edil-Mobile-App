// User model
const db = require('../config/db');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');

// Create users table if it doesn't exist
const createTableQuery = `
  CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10),
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
  );
`;

db.query(createTableQuery)
  .then(() => console.log('Users table created or already exists'))
  .catch(err => console.error('Error creating users table:', err));

class User {
  constructor(phoneNumber, email, fullName, password, dateOfBirth, gender) {
    this.phoneNumber = phoneNumber;
    this.email = email;
    this.fullName = fullName;
    this.password = password;
    this.dateOfBirth = dateOfBirth;
    this.gender = gender;
  }

  // Hash password before saving
  static async hashPassword(password) {
    const saltRounds = 10;
    return await bcrypt.hash(password, saltRounds);
  }

  // Create a new user
  async save() {
    const hashedPassword = await User.hashPassword(this.password);
    const query = `
      INSERT INTO users (phone_number, email, full_name, password_hash, date_of_birth, gender)
      VALUES ($1, $2, $3, $4, $5, $6)
      RETURNING id, phone_number, email, full_name, date_of_birth, gender, is_verified, created_at
    `;
    const values = [
      this.phoneNumber,
      this.email,
      this.fullName,
      hashedPassword,
      this.dateOfBirth,
      this.gender
    ];

    const result = await db.query(query, values);
    return result.rows[0];
  }

  // Find user by phone number
  static async findByPhoneNumber(phoneNumber) {
    const query = 'SELECT * FROM users WHERE phone_number = $1';
    const result = await db.query(query, [phoneNumber]);
    return result.rows[0];
  }

  // Find user by ID
  static async findById(id) {
    const query = 'SELECT * FROM users WHERE id = $1';
    const result = await db.query(query, [id]);
    return result.rows[0];
  }

  // Compare password
  static async comparePassword(inputPassword, hashedPassword) {
    return await bcrypt.compare(inputPassword, hashedPassword);
  }

  // Update user verification status
  static async updateVerification(userId, verifiedStatus) {
    const query = 'UPDATE users SET is_verified = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2';
    await db.query(query, [verifiedStatus, userId]);
  }

  // Update user profile
  static async updateProfile(userId, profileData) {
    const { email, fullName, dateOfBirth, gender } = profileData;
    const query = `
      UPDATE users 
      SET email = $1, full_name = $2, date_of_birth = $3, gender = $4, updated_at = CURRENT_TIMESTAMP 
      WHERE id = $5
    `;
    await db.query(query, [email, fullName, dateOfBirth, gender, userId]);
  }
}

module.exports = User;