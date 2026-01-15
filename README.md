# Monorepo - Flutter Web Frontend + Node.js Backend

This is a monorepo containing:
- **frontend/**: Flutter Web application
- **backend/**: Node.js server with authentication

## Login Flow

1. User clicks login in Flutter web app (`/login`)
2. Flutter redirects to Node.js HTML login page
3. User authenticates on Node.js page (any username/password works)
4. Node.js redirects back to Flutter web app callback URL (`http://localhost:8080/auth/callback?token=...&username=...`)
5. Flutter web app receives callback via URL parameters and navigates to `/home`

## Setup

### Prerequisites
- Node.js (v14 or higher)
- Flutter SDK (v3.0 or higher)
- Android Studio / Xcode (for mobile development)

### Backend Setup
```bash
cd backend
npm install
npm start
```

The backend will run on `http://localhost:3000`

### Frontend Setup (Flutter Web)
```bash
cd frontend
flutter pub get
flutter run -d chrome
# or
flutter run -d web-server --web-port=8080
```

The Flutter web app will run on `http://localhost:8080` (or the port shown in terminal)

## Configuration

- **Backend URL**: `http://localhost:3000`
- **Flutter Web URL**: `http://localhost:8080` (default)
- **Flutter Callback URL**: `http://localhost:8080/auth/callback` (auto-detected from current origin)
- **Login Endpoint**: `http://localhost:3000/login`
- **Auth API**: `POST http://localhost:3000/api/auth`

## Testing the Flow

1. Start the backend server: `cd backend && npm start`
2. Start the Flutter app: `cd frontend && flutter run`
3. Click the "Login" button in the Flutter app
4. Enter any username and password in the Node.js login page
5. Click "Sign In" - you should be redirected back to Flutter home page

## Project Structure

```
re-direct/
├── backend/
│   ├── server.js          # Express server
│   ├── package.json       # Node.js dependencies
│   └── public/
│       └── login.html     # HTML login page
├── frontend/
│   ├── lib/
│   │   └── main.dart      # Flutter app entry point
│   ├── pubspec.yaml       # Flutter dependencies
│   └── android/           # Android configuration
│   └── ios/               # iOS configuration
└── README.md
```

## Notes

- The authentication is simplified for demo purposes. In production, implement proper JWT tokens, password hashing, and user validation.
- This setup is designed for **Flutter Web**. The callback URL is automatically detected from the current origin.
- The Node.js backend redirects directly to the Flutter web app after authentication.
- Make sure both servers are running: backend on port 3000 and Flutter web on port 8080 (or adjust ports as needed).
