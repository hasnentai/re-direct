# Redirect Equivalents: Java vs JavaScript/Node.js

## Java Backend (Spring Boot)
```java
ResponseEntity.status(HttpStatus.FOUND)
    .header("Location", redirectUrl)
    .build();
```

**What it does:**
- `HttpStatus.FOUND` = HTTP 302 (Temporary Redirect)
- Sets `Location` header with the redirect URL
- Browser automatically follows the redirect

## JavaScript/Node.js Equivalents

### Option 1: Server-Side Redirect (Direct Equivalent)

**Node.js/Express:**
```javascript
// Exact equivalent - 302 redirect with Location header
res.status(302).header('Location', redirectUrl).end();

// OR using Express shortcut:
res.redirect(302, redirectUrl);

// OR (302 is default):
res.redirect(redirectUrl);
```

**When to use:**
- Form submission (not AJAX/fetch)
- Direct HTTP request
- Browser automatically follows redirect

**Example with form:**
```html
<form action="/api/auth" method="POST">
  <input name="username" />
  <input name="password" type="password" />
  <button type="submit">Login</button>
</form>
```

### Option 2: Client-Side Redirect (Current Implementation)

**JavaScript in browser:**
```javascript
// Equivalent redirect behavior
window.location.href = redirectUrl;

// OR
window.location.replace(redirectUrl); // Doesn't add to history
```

**When to use:**
- AJAX/fetch requests
- Need to handle response before redirect
- Want to show loading states

**Current implementation:**
```javascript
const response = await fetch('/api/auth', {
  method: 'POST',
  body: JSON.stringify({ username, password })
});
const data = await response.json();
if (data.success) {
  window.location.href = data.redirectUrl; // Client-side redirect
}
```

## Comparison

| Aspect | Java (302) | Node.js Server (302) | JavaScript Client |
|--------|------------|----------------------|-------------------|
| HTTP Status | 302 | 302 | N/A (client-side) |
| Location Header | ✅ Set | ✅ Set | N/A |
| Browser Follows | ✅ Automatic | ✅ Automatic | ✅ Manual |
| Works with AJAX | ❌ No | ❌ No | ✅ Yes |
| History Entry | ✅ Yes | ✅ Yes | ✅ Yes (href) / ❌ No (replace) |

## Recommendation

**For your current setup (using fetch/AJAX):**
- Keep using `window.location.href = redirectUrl` ✅
- This is the correct approach for AJAX-based authentication

**If you want exact Java behavior:**
- Change form to submit directly (not via fetch)
- Use `res.redirect(302, redirectUrl)` on server
- Remove the JSON response and client-side redirect code

## HTTP Status Codes Reference

- **302 Found**: Temporary redirect (what Java `HttpStatus.FOUND` uses)
- **301 Moved Permanently**: Permanent redirect
- **307 Temporary Redirect**: Similar to 302, but preserves HTTP method
- **308 Permanent Redirect**: Similar to 301, but preserves HTTP method
