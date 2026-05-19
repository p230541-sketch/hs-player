# How to Get Your Jamendo Client ID

## Quick Steps (5 minutes)

### Step 1: Register at Jamendo Developer Portal

1. **Go to:** https://devportal.jamendo.com/
2. **Click:** "Sign Up" or "Register"
3. **Fill in:**
   - Email address
   - Password
   - Accept terms
4. **Verify:** Check your email and click the verification link

### Step 2: Create an Application

1. **Log in** to https://devportal.jamendo.com/
2. **Click:** "Create Application" or "New Application"
3. **Fill in the form:**
   ```
   Application Name: HS Player
   Description: Music streaming app for independent artists
   Website: https://github.com/yourusername/hs-player (or your repo)
   Application Type: Mobile App
   ```
4. **Submit** the form

### Step 3: Get Your Client ID

1. **Go to:** "My Applications" or "Applications"
2. **Click** on your application name
3. **Copy** the **Client ID** (looks like: `a1b2c3d4`)
4. **Save it** somewhere safe

### Step 4: Update Your Code

1. **Open:** `lib/services/jamendo_service.dart`
2. **Find this line:**
   ```dart
   static const String _clientId = '56d30c95';  // Replace with YOUR Client ID!
   ```
3. **Replace with your Client ID:**
   ```dart
   static const String _clientId = 'YOUR_CLIENT_ID_HERE';
   ```
4. **Save** the file

### Step 5: Test It

```bash
flutter clean
flutter pub get
flutter run
```

Then search for music and verify it works!

---

## Detailed Instructions with Screenshots

### 1. Go to Jamendo Developer Portal

**URL:** https://devportal.jamendo.com/

**What you'll see:**
- Homepage with "Sign Up" button
- Information about the API
- Documentation links

### 2. Sign Up

**Click:** "Sign Up" button

**Fill in:**
```
Email: your-email@example.com
Password: (strong password)
Confirm Password: (same password)
☑ I accept the Terms of Service
☑ I accept the Privacy Policy
```

**Click:** "Create Account"

### 3. Verify Email

**Check your email** for a message from Jamendo

**Subject:** "Verify your Jamendo Developer account"

**Click** the verification link in the email

### 4. Log In

**Go to:** https://devportal.jamendo.com/

**Enter:**
- Your email
- Your password

**Click:** "Log In"

### 5. Create Application

**Click:** "Create Application" or "New Application"

**Fill in the form:**

| Field | Value | Example |
|-------|-------|---------|
| **Application Name** | Your app name | HS Player |
| **Description** | What your app does | Music streaming app for discovering independent artists |
| **Website** | Your website or GitHub | https://github.com/yourusername/hs-player |
| **Application Type** | Select type | Mobile Application |
| **Platform** | Select platform | Android / iOS |

**Click:** "Submit" or "Create"

### 6. Get Client ID

**After creating the application:**

1. You'll see your application in the dashboard
2. Click on the application name
3. You'll see:
   ```
   Client ID: a1b2c3d4e5f6g7h8
   ```
4. **Copy this ID!**

### 7. Update Code

**Open:** `lib/services/jamendo_service.dart`

**Find:**
```dart
static const String _clientId = '56d30c95';  // Replace with YOUR Client ID!
```

**Replace with:**
```dart
static const String _clientId = 'a1b2c3d4e5f6g7h8';  // Your actual Client ID
```

**Save** the file

### 8. Rebuild and Test

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Run the app
flutter run
```

**Test:**
1. Open the app
2. Go to Search
3. Search for "jazz" or "electronic"
4. You should see results!
5. Tap a song to play

---

## Troubleshooting

### Issue: "Invalid Client ID"

**Cause:** Client ID is incorrect or not activated

**Solution:**
1. Double-check you copied the entire Client ID
2. Make sure there are no extra spaces
3. Verify the Client ID in the Jamendo Developer Portal
4. Wait a few minutes (new IDs may take time to activate)

### Issue: "Unauthorized"

**Cause:** Client ID not authorized for your domain

**Solution:**
1. Check your application settings in Jamendo portal
2. Make sure the application is "Active"
3. Verify the application type is correct

### Issue: "Rate Limit Exceeded"

**Cause:** Too many API calls

**Solution:**
1. Free tier: 10,000 calls/day
2. Wait until the next day
3. Consider upgrading if needed

### Issue: Still Using Demo ID

**Symptom:** App works but shows "suspended" errors

**Solution:**
1. Make sure you updated the code
2. Run `flutter clean`
3. Run `flutter pub get`
4. Rebuild the app

---

## API Limits

### Free Tier (No Credit Card Required)

| Feature | Limit |
|---------|-------|
| **API Calls** | 10,000 per day |
| **Tracks** | Unlimited access |
| **Search** | Unlimited |
| **Streaming** | Unlimited |
| **Commercial Use** | ✅ Allowed (with attribution) |
| **Cost** | 💰 FREE |

### What Counts as an API Call?

- ✅ Each search query = 1 call
- ✅ Each trending request = 1 call
- ✅ Each genre search = 1 call
- ❌ Streaming audio = 0 calls (direct MP3 URLs)
- ❌ Displaying results = 0 calls

**Example:**
- User searches 10 times = 10 calls
- User plays 100 songs = 0 additional calls
- **Total:** 10 calls used

---

## Best Practices

### 1. **Keep Your Client ID Secret**

❌ **Don't:**
```dart
// Don't commit your real Client ID to public repos
static const String _clientId = 'your-real-id-here';
```

✅ **Do:**
```dart
// Use environment variables or config files
static const String _clientId = String.fromEnvironment(
  'JAMENDO_CLIENT_ID',
  defaultValue: 'demo-id-for-development',
);
```

### 2. **Monitor Your Usage**

- Check the Jamendo Developer Portal regularly
- View your API usage statistics
- Set up alerts if approaching limits

### 3. **Cache Results**

```dart
// Cache search results to reduce API calls
final cachedResults = <String, List<SearchResult>>{};

Future<List<SearchResult>> searchMusic(String query) async {
  // Check cache first
  if (cachedResults.containsKey(query)) {
    return cachedResults[query]!;
  }
  
  // Make API call
  final results = await _fetchFromAPI(query);
  
  // Cache results
  cachedResults[query] = results;
  
  return results;
}
```

### 4. **Handle Errors Gracefully**

```dart
try {
  final results = await jamendoService.searchMusic(query);
  // Use results
} catch (e) {
  if (e.toString().contains('rate limit')) {
    showError('Too many searches. Please try again later.');
  } else if (e.toString().contains('unauthorized')) {
    showError('API key issue. Please contact support.');
  } else {
    showError('Search failed. Please try again.');
  }
}
```

---

## Alternative: Use Demo ID for Testing

If you just want to test quickly:

**Current demo ID:** `56d30c95`

**Limitations:**
- May be rate-limited
- May be suspended
- Shared with other developers
- Not suitable for production

**For production, always get your own Client ID!**

---

## Support

### Jamendo Support

- **Developer Portal:** https://devportal.jamendo.com/
- **Documentation:** https://developer.jamendo.com/v3.0
- **Support Email:** api@jamendo.com
- **Community:** https://community.jamendo.com/

### Common Questions

**Q: Is it really free?**
A: Yes! 10,000 calls/day, no credit card required.

**Q: Can I use it commercially?**
A: Yes, with proper attribution to Jamendo and artists.

**Q: What if I need more than 10,000 calls/day?**
A: Contact Jamendo for enterprise plans.

**Q: How long does approval take?**
A: Usually instant, but can take up to 24 hours.

---

## Quick Reference

```bash
# 1. Register
https://devportal.jamendo.com/

# 2. Create Application
Name: HS Player
Type: Mobile App

# 3. Copy Client ID
Client ID: a1b2c3d4e5f6g7h8

# 4. Update Code
lib/services/jamendo_service.dart
Line: static const String _clientId = 'YOUR_ID';

# 5. Rebuild
flutter clean && flutter pub get && flutter run
```

---

**Status: Ready to get your Client ID! 🎵**

Takes only 5 minutes and it's completely FREE!
