const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
// Use environment variable PORT for production (Render, Railway, etc.) or default to 3000
const PORT = process.env.PORT || 3000;

// Middleware
// Configure CORS to allow cross-origin requests from any domain
// In production, specify exact origins for security
const corsOptions = {
  origin: '*', // Allow all origins (use specific domains in production)
  credentials: true,
  methods: ['GET', 'POST', 'OPTIONS', 'PUT', 'DELETE', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept', 'Origin'],
  exposedHeaders: ['Location'], // Expose Location header for redirects
  preflightContinue: false,
  optionsSuccessStatus: 204
};

app.use(cors(corsOptions));

// Handle preflight requests explicitly
app.options('*', cors(corsOptions));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// API routes should be defined BEFORE static middleware
// Serve login HTML page
app.get('/login', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'login.html'));
});

// Authentication endpoint - POST method
// Accepts both JSON (from fetch) and form-encoded (from direct form submission)
app.post('/api/auth', (req, res) => {
  // Support both JSON and form-encoded data
  const username = req.body.username;
  const password = req.body.password;
  
  // Get callback URL from query parameter, form field, or use default
  const callbackUrl = req.query.callback || req.body.callback || 'http://localhost:8080/homepage/chargeSelectionScreen';
  
  // Simple authentication (replace with real auth logic)
  if (username && password) {
    // Generate a simple token (in production, use JWT or similar)
    const token = Buffer.from(`${username}:${Date.now()}`).toString('base64');
    
    // Redirect to Flutter web app with token
    const redirectUrl = `${callbackUrl}?token=${token}&username=${username}`;
    
    // Server-side 302 redirect (matches Java ResponseEntity.status(HttpStatus.FOUND))
    // Browser will automatically follow this redirect - true top-level redirect
    res.status(302)
      .header('Location', redirectUrl)
      .header('Access-Control-Allow-Origin', '*')
      .header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
      .header('Access-Control-Allow-Headers', 'Content-Type, Authorization')
      .header('Access-Control-Expose-Headers', 'Location')
      .end();
  } else {
    // For JSON requests, return JSON error
    if (req.headers['content-type']?.includes('application/json')) {
      res.status(400).json({
        success: false,
        message: 'Username and password are required'
      });
    } else {
      // For form submissions, redirect back to login with error
      res.redirect(`/login?callback=${encodeURIComponent(callbackUrl)}&error=${encodeURIComponent('Username and password are required')}`);
    }
  }
});

// Handle GET requests to /api/auth (for testing/debugging)
app.get('/api/auth', (req, res) => {
  res.status(405).json({
    success: false,
    message: 'Method not allowed. Use POST method to authenticate.',
    endpoint: '/api/auth',
    method: 'POST',
    example: {
      url: '/api/auth?callback=http://localhost:8080/homepage/chargeSelectionScreen',
      method: 'POST',
      body: {
        username: 'your-username',
        password: 'your-password'
      }
    }
  });
});

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

// Static files should be served AFTER API routes
// This ensures /api/* routes are matched before static file serving
app.use(express.static('public'));

// 404 handler for undefined routes
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found',
    path: req.path,
    method: req.method
  });
});

app.listen(PORT, () => {
  console.log(`Backend server running on http://localhost:${PORT}`);
  console.log(`API endpoint: POST http://localhost:${PORT}/api/auth`);
  console.log(`Login page: http://localhost:${PORT}/login`);
});
