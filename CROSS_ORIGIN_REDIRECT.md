# Cross-Origin Redirect Flow

## Scenario: Backend on localhost → Frontend on www.tds.com

### Flow:
1. User opens `http://localhost:3000/login` (backend)
2. User authenticates
3. Backend redirects to `http://www.tds.com/home/chargeSelectionScreen?token=...&username=...`
4. Browser navigates to the new domain
5. Flutter app on `www.tds.com` receives the route and displays the page

## What Happens:

### ✅ What Works:
- **Browser Navigation**: The browser will navigate to the new domain
- **Query Parameters**: Token and username are preserved in the URL
- **Route Matching**: Flutter app matches `/home/:page` route
- **Data Extraction**: Token and username are extracted from query parameters

### ⚠️ Considerations:

1. **Route Configuration**: 
   - Flutter app on `www.tds.com` must have `/home/:page` route configured
   - Currently supports both `/homepage/:page` and `/home/:page`

2. **CORS Configuration**:
   - Backend CORS is configured to allow all origins (`*`)
   - In production, specify exact allowed origins for security:
   ```javascript
   origin: ['http://www.tds.com', 'https://www.tds.com']
   ```

3. **Security**:
   - Token is passed in URL query parameters (visible in browser history)
   - Consider using:
     - HTTP-only cookies
     - Session storage
     - PostMessage API for cross-origin communication

4. **Server Configuration**:
   - The server hosting `www.tds.com` must serve `index.html` for all routes
   - This is required for path-based routing to work on refresh

## Example Usage:

### Backend Redirect:
```javascript
// In login.html or server.js
const callbackUrl = 'http://www.tds.com/home/chargeSelectionScreen';
const redirectUrl = `${callbackUrl}?token=${token}&username=${username}`;
window.location.href = redirectUrl;
```

### Flutter App Receives:
- URL: `http://www.tds.com/home/chargeSelectionScreen?token=abc123&username=user1`
- Route matched: `/home/:page`
- Parameters extracted:
  - `page`: `chargeSelectionScreen`
  - `token`: `abc123`
  - `username`: `user1`

## Production Recommendations:

1. **Use HTTPS**: Always use HTTPS for production redirects
2. **Validate Origins**: Whitelist allowed callback URLs
3. **Secure Tokens**: Use short-lived tokens or session-based auth
4. **Error Handling**: Handle cases where redirect fails or domain is unreachable
