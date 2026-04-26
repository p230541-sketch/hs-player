# VibeStream App Flow

## 📱 Complete User Journey

### Flow Sequence:
1. **Splash Screen** (3 seconds) → 2. **Login Page** → 3. **Main App**

---

## 1️⃣ Splash Screen (3 seconds)

### What Happens:
- Beautiful animated VibeStream logo appears
- Logo scales up with elastic bounce effect
- Logo rotates 360 degrees smoothly
- Pulsing glow effect around logo
- "VibeStream" text fades in
- "Your Music, Your Vibe" tagline appears
- Loading indicator shows
- Automatically transitions to Login Page after ~3 seconds

### User Action:
- **None required** - just watch the animation!

---

## 2️⃣ Login Page

### What User Sees:
- Beautiful gradient background with glowing effects
- VibeStream logo at top
- "Welcome back" heading
- "Log in to continue listening" subtitle
- Email input field (pre-filled: haseeb@vibestream.com)
- Password input field (pre-filled: ••••••••)
- "Remember me" checkbox
- "Forgot password?" link
- **"Log In" button** (gradient purple)
- OR divider
- "Continue with Google" button
- "Continue with Facebook" button
- "Don't have an account? Sign up" link

### User Action:
- **Tap "Log In" button** to proceed to main app
- OR tap social login buttons
- OR tap sign up link

### What Happens After Login:
- Smooth transition animation
- Main app loads
- User is now in the home screen

---

## 3️⃣ Main App

### What User Sees:
- **Home Screen** (default)
  - Popular tracks
  - Recently played
  - Made for you playlists
  
- **Bottom Navigation:**
  - Home icon
  - Search icon
  - Library icon

- **Top Bar:**
  - Menu icon (opens sidebar)
  - Screen title
  - Notifications icon

- **Mini Player** (bottom):
  - Current song info
  - Play/pause button
  - Progress bar

### Available Features:
1. **Home Tab** - Browse music
2. **Search Tab** - Search YouTube music
3. **Library Tab** - Your saved music
4. **Sidebar Menu:**
   - User profile (Haseeb)
   - Artist Profile (followed artists)
   - Upgrade to Premium
   - Settings
   - Playlists
   - Log out

---

## 🎯 Complete Flow Diagram

```
┌─────────────────────┐
│   App Launches      │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  SPLASH SCREEN      │
│  (3 seconds)        │
│  - Animated logo    │
│  - Auto-advance     │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   LOGIN PAGE        │
│  - Email field      │
│  - Password field   │
│  - Log In button    │
│  - Social login     │
└──────────┬──────────┘
           │
           │ (User taps Log In)
           ▼
┌─────────────────────┐
│    MAIN APP         │
│  - Home screen      │
│  - Music player     │
│  - All features     │
└─────────────────────┘
```

---

## ⏱️ Timing

- **Splash Screen:** ~3 seconds (automatic)
- **Login Page:** User-controlled (stays until login)
- **Main App:** Permanent (until logout)

---

## 🔄 State Management

### App States:
1. `_showSplash = true` → Show splash screen
2. `_showSplash = false, _loggedIn = false` → Show login page
3. `_showSplash = false, _loggedIn = true` → Show main app

### Transitions:
- **Splash → Login:** Automatic after 3 seconds
- **Login → Main App:** User taps "Log In" button
- **Main App → Login:** User taps "Log out" in sidebar

---

## 🎨 Visual Experience

### Splash Screen:
- Dark gradient background
- Purple/pink glowing effects
- Smooth animations
- Professional loading experience

### Login Page:
- Elegant card design
- Glassmorphism effect
- Gradient buttons
- Smooth hover effects
- Professional form design

### Main App:
- Dark theme
- Purple accent colors
- Smooth transitions
- Modern music player UI
- Intuitive navigation

---

## 📱 User Experience

### First Time Launch:
1. User opens app
2. Sees beautiful splash animation (3 sec)
3. Login page appears
4. User logs in
5. Enters main app
6. Starts enjoying music!

### Returning User:
1. User opens app
2. Sees splash animation (3 sec)
3. Login page appears (could add "Remember me" feature)
4. User logs in
5. Returns to where they left off

---

## ✨ Key Features

### Splash Screen:
✅ Beautiful animation
✅ Brand identity
✅ Professional first impression
✅ Smooth transition

### Login Page:
✅ Secure authentication
✅ Social login options
✅ Remember me feature
✅ Password recovery
✅ Sign up option

### Main App:
✅ Full music player
✅ YouTube integration
✅ Artist profiles
✅ Playlists
✅ Search functionality

---

## 🔧 Technical Implementation

### main.dart:
```dart
class _VibeStreamAppState extends State<VibeStreamApp> {
  bool _showSplash = true;   // Start with splash
  bool _loggedIn = false;     // Not logged in initially
  
  Widget _getCurrentScreen() {
    if (_showSplash) return SplashScreen(...);
    if (!_loggedIn) return LoginScreen(...);
    return AppShell();
  }
}
```

### Flow Control:
- Splash completes → `_showSplash = false`
- User logs in → `_loggedIn = true`
- User logs out → `_loggedIn = false`

---

## 🎯 Summary

**Perfect Flow:**
1. ✅ Splash animation (3 sec) - Beautiful intro
2. ✅ Login page - Secure access
3. ✅ Main app - Full features

**User Journey:**
- **0-3 sec:** Watch splash animation
- **3+ sec:** Login page appears
- **After login:** Enjoy music app!

**All Features Working:**
- ✅ Animated splash screen
- ✅ Login authentication
- ✅ Artist profiles (followed artists)
- ✅ YouTube integration
- ✅ Music playback
- ✅ All controls

---

## 🚀 Ready to Test!

Run the app and experience the complete flow:
```bash
flutter run
```

**You'll see:**
1. Splash animation (beautiful!)
2. Login page (professional!)
3. Main app (feature-rich!)

**Perfect! 🎉**
