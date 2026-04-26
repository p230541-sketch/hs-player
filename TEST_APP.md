# VibeStream - Complete Testing Guide

## 🧪 Testing Checklist

Use this guide to test all features systematically.

---

## 1. Authentication Testing

### Test 1.1: Sign Up with Email
- [ ] Open app
- [ ] Click "Sign up"
- [ ] Enter email: `test@example.com`
- [ ] Enter password: `Test123456`
- [ ] Enter username: `testuser`
- [ ] Click "Sign Up"
- [ ] **Expected:** Success message, email sent
- [ ] **Check:** Email received in inbox

### Test 1.2: Email Verification
- [ ] Open verification email
- [ ] Click verification link
- [ ] **Expected (Desktop):** Browser opens (may show localhost error, but verification works)
- [ ] **Expected (Mobile):** App opens automatically
- [ ] **Verify:** Can now log in

### Test 1.3: Log In
- [ ] Enter email: `test@example.com`
- [ ] Enter password: `Test123456`
- [ ] Click "Sign In"
- [ ] **Expected:** Successfully logged in, home screen appears

### Test 1.4: Google Sign In
- [ ] Click "Continue with Google"
- [ ] Select Google account
- [ ] **Expected:** Logged in immediately
- [ ] **Verify:** Profile created in Supabase

### Test 1.5: Log Out
- [ ] Click profile/menu
- [ ] Click "Log out"
- [ ] **Expected:** Returned to login screen

---

## 2. Music Playback Testing

### Test 2.1: Search for Music
- [ ] Click search icon
- [ ] Type: "Imagine Dragons"
- [ ] **Expected:** Search results appear
- [ ] **Verify:** Thumbnails load, titles show

### Test 2.2: Play a Song
- [ ] Click on a search result
- [ ] **Expected:** Song starts playing
- [ ] **Verify:** Progress bar moves
- [ ] **Verify:** Time updates

### Test 2.3: Playback Controls
- [ ] Click pause button
- [ ] **Expected:** Music pauses
- [ ] Click play button
- [ ] **Expected:** Music resumes
- [ ] Click next button
- [ ] **Expected:** Next song plays
- [ ] Click previous button
- [ ] **Expected:** Previous song plays

### Test 2.4: Seek in Progress Bar
- [ ] Drag progress bar slider
- [ ] **Expected:** Song jumps to that position
- [ ] **Verify:** Time updates correctly

### Test 2.5: Volume Control
- [ ] Adjust volume slider
- [ ] **Expected:** Volume changes
- [ ] Mute/unmute
- [ ] **Expected:** Sound mutes/unmutes

### Test 2.6: Shuffle Mode
- [ ] Click shuffle button
- [ ] **Expected:** Button highlights
- [ ] Play multiple songs
- [ ] **Verify:** Songs play in random order

### Test 2.7: Repeat Mode
- [ ] Click repeat button once
- [ ] **Expected:** Repeat all (icon shows)
- [ ] Click again
- [ ] **Expected:** Repeat one (icon shows)
- [ ] Click again
- [ ] **Expected:** Repeat off

---

## 3. Library Management Testing

### Test 3.1: Like a Song
- [ ] Play a song
- [ ] Click heart/like button
- [ ] **Expected:** Button fills/highlights
- [ ] **Verify:** Song appears in "Liked Songs"

### Test 3.2: Unlike a Song
- [ ] Go to "Liked Songs"
- [ ] Click heart button on a song
- [ ] **Expected:** Song removed from list

### Test 3.3: Create Playlist
- [ ] Go to Library
- [ ] Click "Create Playlist"
- [ ] Enter name: "My Test Playlist"
- [ ] Click "Create"
- [ ] **Expected:** Playlist created
- [ ] **Verify:** Appears in library

### Test 3.4: Add Song to Playlist
- [ ] Play a song
- [ ] Click menu (three dots)
- [ ] Click "Add to playlist"
- [ ] Select a playlist
- [ ] **Expected:** Song added
- [ ] **Verify:** Song appears in playlist

### Test 3.5: Create Album
- [ ] Go to Library
- [ ] Click "Create Album"
- [ ] Enter name: "My Test Album"
- [ ] Click "Create"
- [ ] **Expected:** Album created

### Test 3.6: Add Song to Album
- [ ] Play a song
- [ ] Click menu (three dots)
- [ ] Click "Add to album"
- [ ] Select an album
- [ ] **Expected:** Song added to album

### Test 3.7: Follow Artist
- [ ] Search for an artist
- [ ] Click on artist
- [ ] Click "Follow"
- [ ] **Expected:** Button changes to "Following"
- [ ] **Verify:** Artist appears in "Artists" section

---

## 4. Cloud Sync Testing

### Test 4.1: Verify Data Saves to Supabase
- [ ] Like a song
- [ ] Go to Supabase dashboard
- [ ] Check `liked_songs` table
- [ ] **Expected:** Song entry exists

### Test 4.2: Test Sync Across Devices
- [ ] Like a song on Device 1
- [ ] Log in on Device 2
- [ ] **Expected:** Liked song appears
- [ ] Create playlist on Device 2
- [ ] Check Device 1
- [ ] **Expected:** Playlist appears

### Test 4.3: Offline Mode
- [ ] Disconnect internet
- [ ] Try to play a song
- [ ] **Expected:** Error message or offline indicator
- [ ] Like a song
- [ ] **Expected:** Saved locally
- [ ] Reconnect internet
- [ ] **Expected:** Data syncs to cloud

---

## 5. UI/UX Testing

### Test 5.1: Navigation
- [ ] Click each bottom nav item
- [ ] **Expected:** Correct screen appears
- [ ] **Verify:** Smooth transitions

### Test 5.2: Responsive Design
- [ ] Resize window (desktop)
- [ ] **Expected:** UI adapts
- [ ] Rotate device (mobile)
- [ ] **Expected:** Layout adjusts

### Test 5.3: Animations
- [ ] Click buttons
- [ ] **Expected:** Smooth animations
- [ ] Scroll lists
- [ ] **Expected:** Smooth scrolling
- [ ] Open/close screens
- [ ] **Expected:** Smooth transitions

### Test 5.4: Context Menus
- [ ] Long press on a song (mobile)
- [ ] Right click on a song (desktop)
- [ ] **Expected:** Context menu appears
- [ ] **Verify:** All options work

---

## 6. Performance Testing

### Test 6.1: App Startup
- [ ] Close app completely
- [ ] Open app
- [ ] **Expected:** Loads in < 3 seconds
- [ ] **Verify:** No crashes

### Test 6.2: Music Loading
- [ ] Search for a song
- [ ] Click to play
- [ ] **Expected:** Starts playing in < 2 seconds
- [ ] **Verify:** No buffering issues

### Test 6.3: Scrolling Performance
- [ ] Scroll through long lists
- [ ] **Expected:** Smooth, no lag
- [ ] **Verify:** 60 FPS

### Test 6.4: Memory Usage
- [ ] Play music for 30 minutes
- [ ] **Expected:** No memory leaks
- [ ] **Verify:** App doesn't slow down

### Test 6.5: Battery Usage (Mobile)
- [ ] Play music for 1 hour
- [ ] **Expected:** Reasonable battery drain
- [ ] **Verify:** Device doesn't overheat

---

## 7. Error Handling Testing

### Test 7.1: Network Errors
- [ ] Disconnect internet
- [ ] Try to search
- [ ] **Expected:** Error message shown
- [ ] **Verify:** App doesn't crash

### Test 7.2: Invalid Login
- [ ] Enter wrong password
- [ ] Click "Sign In"
- [ ] **Expected:** Error message shown
- [ ] **Verify:** Clear error explanation

### Test 7.3: Empty States
- [ ] View library with no songs
- [ ] **Expected:** "No songs yet" message
- [ ] **Verify:** Helpful instructions shown

### Test 7.4: Invalid Song URL
- [ ] Try to play unavailable song
- [ ] **Expected:** Error message
- [ ] **Verify:** App continues working

---

## 8. Security Testing

### Test 8.1: Authentication Required
- [ ] Log out
- [ ] Try to access library
- [ ] **Expected:** Redirected to login

### Test 8.2: Session Persistence
- [ ] Log in
- [ ] Close app
- [ ] Reopen app
- [ ] **Expected:** Still logged in

### Test 8.3: Secure Data
- [ ] Check Supabase RLS policies
- [ ] **Expected:** Users can only see their own data
- [ ] Try to access another user's data
- [ ] **Expected:** Access denied

---

## 9. Mobile-Specific Testing

### Test 9.1: Deep Linking
- [ ] Sign up with email
- [ ] Click verification link from phone
- [ ] **Expected:** App opens automatically
- [ ] **Verify:** Email verified

### Test 9.2: Background Playback
- [ ] Play a song
- [ ] Press home button
- [ ] **Expected:** Music continues playing
- [ ] **Verify:** Notification shows controls

### Test 9.3: Lock Screen Controls
- [ ] Play a song
- [ ] Lock device
- [ ] **Expected:** Controls on lock screen
- [ ] **Verify:** Can control playback

### Test 9.4: Notifications
- [ ] Play a song
- [ ] **Expected:** Notification appears
- [ ] **Verify:** Shows song info
- [ ] **Verify:** Controls work

---

## 10. Edge Cases Testing

### Test 10.1: Very Long Song Title
- [ ] Search for song with long title
- [ ] **Expected:** Title truncates properly
- [ ] **Verify:** No UI overflow

### Test 10.2: Special Characters
- [ ] Search for: "Beyoncé"
- [ ] **Expected:** Results appear correctly
- [ ] **Verify:** Special characters handled

### Test 10.3: Rapid Clicking
- [ ] Click play/pause rapidly
- [ ] **Expected:** No crashes
- [ ] **Verify:** Handles gracefully

### Test 10.4: Queue Management
- [ ] Add 50 songs to queue
- [ ] **Expected:** All songs added
- [ ] **Verify:** Can scroll through queue

---

## 📊 Test Results Template

```
Test Date: ___________
Tester: ___________
Platform: [ ] Windows [ ] Android [ ] iOS [ ] Web
Version: 1.0.0

Authentication: [ ] Pass [ ] Fail
Music Playback: [ ] Pass [ ] Fail
Library Management: [ ] Pass [ ] Fail
Cloud Sync: [ ] Pass [ ] Fail
UI/UX: [ ] Pass [ ] Fail
Performance: [ ] Pass [ ] Fail
Error Handling: [ ] Pass [ ] Fail
Security: [ ] Pass [ ] Fail
Mobile Features: [ ] Pass [ ] Fail
Edge Cases: [ ] Pass [ ] Fail

Overall Status: [ ] Ready for Production [ ] Needs Fixes

Issues Found:
1. ___________
2. ___________
3. ___________

Notes:
___________
___________
___________
```

---

## 🐛 Bug Reporting Template

```
**Bug Title:** ___________

**Severity:** [ ] Critical [ ] High [ ] Medium [ ] Low

**Platform:** [ ] Windows [ ] Android [ ] iOS [ ] Web

**Steps to Reproduce:**
1. ___________
2. ___________
3. ___________

**Expected Behavior:**
___________

**Actual Behavior:**
___________

**Screenshots:**
(Attach if applicable)

**Additional Context:**
___________
```

---

## ✅ Sign-Off

Once all tests pass:

- [ ] All features tested
- [ ] No critical bugs
- [ ] Performance acceptable
- [ ] Security verified
- [ ] Documentation complete
- [ ] Ready for production

**Signed:** ___________  
**Date:** ___________  
**Status:** ___________

---

*Use this guide to ensure complete testing coverage before production deployment.*
