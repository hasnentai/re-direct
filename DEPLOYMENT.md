# Deployment Guide

This guide covers deploying the backend and frontend to free hosting services.

## Quick Deploy Options

### Option 1: Render (Recommended - Easiest)

#### Backend (Node.js) on Render:
1. Go to [render.com](https://render.com) and sign up
2. Click "New +" → "Web Service"
3. Connect your GitHub repo (or use manual deploy)
4. Settings:
   - **Name**: `auth-backend`
   - **Environment**: `Node`
   - **Build Command**: `npm install`
   - **Start Command**: `npm start`
   - **Root Directory**: `backend`
5. Add environment variable (if needed):
   - `NODE_ENV=production`
6. Click "Create Web Service"
7. Your backend will be at: `https://your-app.onrender.com`

#### Frontend (Flutter Web) on Render:
1. Build Flutter web app:
   ```bash
   cd frontend
   flutter build web --release
   ```
2. In Render, click "New +" → "Static Site"
3. Connect your repo
4. Settings:
   - **Root Directory**: `frontend/build/web`
   - **Build Command**: `cd frontend && flutter build web --release`
5. Your frontend will be at: `https://your-app.onrender.com`

---

### Option 2: Railway (Simple & Fast)

#### Backend on Railway:
1. Go to [railway.app](https://railway.app) and sign up
2. Click "New Project" → "Deploy from GitHub repo"
3. Select your repo
4. Add service → Select `backend` folder
5. Railway auto-detects Node.js
6. Add environment variable:
   - `PORT` (Railway sets this automatically)
7. Deploy! Your backend will be at: `https://your-app.railway.app`

#### Frontend on Railway:
1. Build Flutter web:
   ```bash
   cd frontend
   flutter build web --release
   ```
2. In Railway, add new service → Static Files
3. Point to `frontend/build/web` directory
4. Deploy!

---

### Option 3: Vercel (Great for Frontend)

#### Backend on Vercel:
1. Go to [vercel.com](https://vercel.com) and sign up
2. Import your GitHub repo
3. Configure:
   - **Root Directory**: `backend`
   - **Framework Preset**: Other
   - **Build Command**: `npm install`
   - **Output Directory**: Leave empty
   - **Install Command**: `npm install`
4. Add environment variables if needed
5. Deploy!

#### Frontend on Vercel:
1. Import repo in Vercel
2. Configure:
   - **Root Directory**: `frontend`
   - **Framework Preset**: Other
   - **Build Command**: `flutter build web --release`
   - **Output Directory**: `build/web`
3. Deploy!

---

## Step-by-Step: Render Deployment

### 1. Prepare Backend

Update `server.js` to use environment variable for port:

```javascript
const PORT = process.env.PORT || 3000;
```

### 2. Prepare Frontend

Update Flutter app to use production backend URL:

```dart
// In main.dart, update the backend URL
final backendUrl = kIsWeb 
    ? 'https://your-backend.onrender.com'  // Production
    : 'http://localhost:3000';              // Development
```

### 3. Deploy Backend

1. Push code to GitHub
2. Go to Render.com → New Web Service
3. Connect GitHub repo
4. Settings:
   - **Name**: `auth-backend`
   - **Root Directory**: `backend`
   - **Build**: `npm install`
   - **Start**: `npm start`
5. Deploy!

### 4. Deploy Frontend

1. Build Flutter web:
   ```bash
   cd frontend
   flutter build web --release
   ```
2. In Render → New Static Site
3. Connect repo
4. Settings:
   - **Root Directory**: `frontend/build/web`
   - **Build Command**: `cd frontend && flutter build web --release`
5. Update backend URL in Flutter code to point to Render backend
6. Deploy!

---

## Environment Variables

### Backend (.env or Render/Railway settings):
```
PORT=3000
NODE_ENV=production
```

### Frontend (update in code):
- Backend URL: Update `http://localhost:3000` to your deployed backend URL

---

## Testing After Deployment

1. **Backend**: Visit `https://your-backend.onrender.com/health`
   - Should return: `{"status":"ok"}`

2. **Frontend**: Visit `https://your-frontend.onrender.com`
   - Should show login page

3. **Login Flow**:
   - Click login → Opens backend login page
   - Enter credentials → Redirects to Flutter app
   - Should see home page with token

---

## Quick Deploy Scripts

### Build Frontend:
```bash
cd frontend
flutter clean
flutter pub get
flutter build web --release
```

### Test Locally:
```bash
# Backend
cd backend
npm start

# Frontend (in another terminal)
cd frontend
flutter run -d chrome
```

---

## Troubleshooting

### CORS Issues:
- Make sure backend CORS allows your frontend domain
- Update `origin: '*'` to specific domain in production

### Port Issues:
- Render/Railway set PORT automatically
- Use `process.env.PORT || 3000` in server.js

### Build Failures:
- Make sure Flutter SDK is installed
- Check build logs for errors
- Ensure all dependencies are in `pubspec.yaml`

---

## Free Hosting Comparison

| Service | Backend | Frontend | Free Tier |
|---------|---------|----------|-----------|
| Render | ✅ | ✅ | 750 hours/month |
| Railway | ✅ | ✅ | $5 credit/month |
| Vercel | ✅ | ✅ | Unlimited |
| Netlify | ❌ | ✅ | 100GB bandwidth |
| Fly.io | ✅ | ❌ | 3 VMs |

**Recommendation**: Use **Render** for both - it's the easiest and most straightforward!
