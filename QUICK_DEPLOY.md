# Quick Deploy Guide

## 🚀 Fastest Option: Render (Recommended)

### Backend Deployment (5 minutes)

1. **Sign up**: Go to [render.com](https://render.com) (free signup)

2. **Create Web Service**:
   - Click "New +" → "Web Service"
   - Connect your GitHub repository
   - Or use "Public Git repository" and paste your repo URL

3. **Configure**:
   ```
   Name: auth-backend
   Environment: Node
   Root Directory: backend
   Build Command: npm install
   Start Command: npm start
   ```

4. **Deploy**: Click "Create Web Service"
   - Wait 2-3 minutes for deployment
   - Your backend URL: `https://auth-backend-xxxx.onrender.com`

5. **Test**: Visit `https://your-backend-url.onrender.com/health`
   - Should see: `{"status":"ok"}`

### Frontend Deployment (5 minutes)

1. **Build Flutter Web**:
   ```bash
   cd frontend
   flutter build web --release
   ```

2. **Update Backend URL** in Flutter:
   - Edit `frontend/lib/main.dart`
   - Find `http://localhost:3000`
   - Replace with your Render backend URL

3. **Create Static Site** in Render:
   - Click "New +" → "Static Site"
   - Connect your GitHub repo
   - Configure:
     ```
     Root Directory: frontend/build/web
     Build Command: cd frontend && flutter build web --release
     ```

4. **Deploy**: Your frontend will be live!

---

## 🔧 Update Flutter Code for Production

Before deploying frontend, update the backend URL:

**File**: `frontend/lib/main.dart`

Find this line (around line 80):
```dart
final loginUrl = Uri.parse(
  'http://localhost:3000/login?callback=${Uri.encodeComponent(callbackUrl)}',
);
```

Replace with:
```dart
// Use environment variable or hardcode production URL
final backendUrl = kIsWeb 
    ? 'https://your-backend-url.onrender.com'  // Your Render backend URL
    : 'http://localhost:3000';                  // Local development

final loginUrl = Uri.parse(
  '$backendUrl/login?callback=${Uri.encodeComponent(callbackUrl)}',
);
```

---

## 📝 Alternative: Railway (Also Free)

### Backend:
1. Go to [railway.app](https://railway.app)
2. "New Project" → "Deploy from GitHub"
3. Select repo → Add service
4. Railway auto-detects Node.js
5. Done! (Takes ~2 minutes)

### Frontend:
1. Build: `cd frontend && flutter build web --release`
2. Railway → New Service → Static Files
3. Point to `frontend/build/web`
4. Deploy!

---

## ✅ Testing Checklist

After deployment:

- [ ] Backend health check works: `/health`
- [ ] Backend login page loads: `/login`
- [ ] Frontend loads correctly
- [ ] Login flow works: Click login → Enter credentials → Redirects to Flutter app
- [ ] Token and username appear in Flutter app

---

## 🐛 Common Issues

**CORS Error?**
- Update backend CORS to allow your frontend domain
- In `server.js`, change `origin: '*'` to your frontend URL

**404 on Backend?**
- Make sure Root Directory is set to `backend`
- Check that `server.js` exists in backend folder

**Frontend Build Fails?**
- Make sure Flutter SDK is installed
- Run `flutter doctor` to check setup
- Check build logs for specific errors

---

## 💡 Pro Tips

1. **Free Tier Limits**:
   - Render: 750 hours/month (enough for testing)
   - Railway: $5 credit/month
   - Both spin down after inactivity (first request may be slow)

2. **Keep Services Awake**:
   - Use [UptimeRobot](https://uptimerobot.com) (free) to ping your backend every 5 minutes

3. **Environment Variables**:
   - Backend PORT is set automatically by Render/Railway
   - No need to configure manually

---

## 🎯 Quick Commands

```bash
# Build frontend
cd frontend
flutter clean
flutter pub get
flutter build web --release

# Test backend locally
cd backend
npm install
npm start

# Test frontend locally
cd frontend
flutter run -d chrome
```

---

**Need help?** Check the full `DEPLOYMENT.md` guide for detailed instructions!
