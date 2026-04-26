# VibeStream Testing Guide 🧪

Complete guide to test all features and ensure everything works properly.

## Pre-Testing Checklist

- [ ] Flutter installed and in PATH
- [ ] Dependencies installed (`flutter pub get`)
- [ ] Music files added to `assets/music/` (see DOWNLOAD_MUSIC.md)
- [ ] No compilation errors (`flutter analyze`)

---

## 1. Login Screen Testing

### Test Cases

**TC1.1: Valid Login**
- Email: `haseeb@vibestream.com`
- Password: `password` (or any 4+ characters)
- Expected: ✅ Navigate to Home Screen

**TC1.2: Invalid Email**
- Email: `invalid-email`
- Password: `password`
- Expected: ❌ Show "Enter a valid email" error

**TC1.3: Short Password**
- Email: `haseeb@vibestream.com`
- Password: `123`
- Expected: ❌ Show "Password must be at least 4 characters" error

**TC1.4: Remember Me**
- Check "Remember me" checkbox
- Expected: ✅ Checkbox toggles on/off

**TC1.5: UI Elements**
- [ ] Gradient background visible
- [ ] Logo displays correctly
- [ ] Social login buttons visible
- [ ] "Forgot password?" link visible
- [ ] "Sign up" link visible

---

## 2. Home Screen Testing

### Test Cases

**TC2.1: Screen Load**
- Expected: ✅ Shows greeting "Good evening, Haseeb"
- Expected: ✅ Shows 6 quick access items
- Expected: ✅ Shows "Daily Mix" hero card
- Expected: ✅ Shows "Recently Played" section
- Expected: ✅ Shows "Made For You" section

**TC2.2: Quick Access Grid**
- Tap any quick access item
- Expected: ✅ Starts playing track
- Expected: ✅ Mini player appears at bottom
- Expected: ✅ Shows snackbar notification

**TC2.3: Daily Mix Card**
- Tap "Daily Mix" card
- Expected: ✅ Starts playing playlist
- Expected: ✅ Mini player updates

**TC2.4: Recently Played**
- Scroll horizontally through items
- Expected: ✅ Smooth scrolling
- Tap any playlist
- Expected: ✅ Starts playing

**TC2.5: Made For You**
- Scroll horizontally through items
- Expected: ✅ Smooth scrolling
- Tap "See all"
- Expected: ✅ Shows snackbar

**TC2.6: History Button**
- Tap history icon in app bar
- Expected: ✅ Shows "History coming soon" snackbar

---

## 3. Search Screen Testing

### Test Cases

**TC3.1: Search Bar**
- Type "pop" in search bar
- Expected: ✅ Filters categories in real-time
- Expected: ✅ Shows "Pop" category
- Expected: ✅ Hides non-matching categories

**TC3.2: Recent Searches**
- View recent searches section
- Expected: ✅ Shows 4 default recent searches
- Tap any recent search
- Expected: ✅ Fills search bar with that term

**TC3.3: Browse Categories**
- View all 8 categories
- Expected: ✅ Pop, Rock, Hip-Hop, Jazz, Electronic, Chill, R&B, Indie
- Tap any category
- Expected: ✅ Adds to recent searches
- Expected: ✅ Shows snackbar

**TC3.4: Clear Recent Searches**
- Tap "Clear" button
- Expected: ✅ Shows confirmation dialog
- Tap "Clear"
- Expected: ✅ Removes all recent searches

**TC3.5: Filter Button**
- Tap filter icon
- Expected: ✅ Shows action sheet with filter options

**TC3.6: Empty Search Results**
- Type "xyz123nonexistent"
- Expected: ✅ Shows "No results found" message

---

## 4. Library Screen Testing

### Test Cases

**TC4.1: Filter Chips**
- View filter chips at top
- Expected: ✅ Shows: Playlists, Artists, Albums, Downloaded
- Tap each chip
- Expected: ✅ Shows snackbar for each

**TC4.2: Featured Playlist**
- View "Inner Bloom" playlist card
- Expected: ✅ Shows gradient background
- Expected: ✅ Shows track count (7 songs)
- Expected: ✅ Shows duration (26 min)

**TC4.3: Play Button**
- Tap large play button
- Expected: ✅ Starts playing playlist from beginning
- Expected: ✅ Mini player appears

**TC4.4: Shuffle Button**
- Tap shuffle button
- Expected: ✅ Button highlights
- Expected: ✅ Shows "Shuffle enabled" snackbar
- Tap again
- Expected: ✅ Shows "Shuffle disabled" snackbar

**TC4.5: More Options (Playlist)**
- Tap three-dot menu on playlist
- Expected: ✅ Shows action sheet with:
  - Add to queue
  - Download
  - Share playlist
  - Edit playlist

**TC4.6: Track List**
- View all 7 tracks
- Expected: ✅ Shows cover art for each
- Expected: ✅ Shows title, artist, duration
- Expected: ✅ Shows "Date added" column

**TC4.7: Play Track**
- Tap any track in list
- Expected: ✅ Starts playing that track
- Expected: ✅ Track row highlights
- Expected: ✅ Mini player updates

**TC4.8: Like Track**
- Tap heart icon on any track
- Expected: ✅ Heart fills with color
- Expected: ✅ Shows "Added to Liked Songs" snackbar
- Tap again
- Expected: ✅ Heart becomes outline
- Expected: ✅ Shows "Removed from Liked Songs" snackbar

**TC4.9: Track More Menu**
- Tap three-dot menu on any track
- Expected: ✅ Shows action sheet with:
  - Add to queue
  - Go to album
  - Share

---

## 5. Artist Screen Testing

### Test Cases

**TC5.1: Screen Load**
- From Library, tap "Artists" chip
- Then tap any artist (or use sidebar)
- Expected: ✅ Shows artist portrait (custom painted)
- Expected: ✅ Shows "Luna Ethereal"
- Expected: ✅ Shows verified badge
- Expected: ✅ Shows "28,492,031 monthly listeners"

**TC5.2: Follow Button**
- Tap "Following" button
- Expected: ✅ Changes to "Follow"
- Expected: ✅ Shows "Unfollowed Luna Ethereal" snackbar
- Tap "Follow"
- Expected: ✅ Changes to "Following"
- Expected: ✅ Shows "Following Luna Ethereal" snackbar

**TC5.3: Share Button**
- Tap share icon
- Expected: ✅ Shows "Link copied!" snackbar

**TC5.4: More Options**
- Tap three-dot menu
- Expected: ✅ Shows action sheet with:
  - Notify me of new releases
  - Share
  - Report

**TC5.5: Popular Tracks**
- View list of 5 popular tracks
- Expected: ✅ Shows ranking numbers (1-5)
- Expected: ✅ Top 3 have gold/silver/bronze styling
- Expected: ✅ Shows play counts
- Expected: ✅ Shows durations

**TC5.6: Play Popular Track**
- Tap any popular track
- Expected: ✅ Starts playing
- Expected: ✅ Mini player updates

**TC5.7: Play All**
- Tap large play button at top
- Expected: ✅ Plays all popular tracks
- Expected: ✅ Starts from track 1

---

## 6. Mini Player Testing

### Test Cases

**TC6.1: Visibility**
- Play any track
- Expected: ✅ Mini player appears at bottom
- Navigate between Home, Search, Library
- Expected: ✅ Mini player persists across screens

**TC6.2: Track Info**
- Expected: ✅ Shows album art
- Expected: ✅ Shows track title
- Expected: ✅ Shows artist name

**TC6.3: Like Button**
- Tap heart icon
- Expected: ✅ Heart fills/unfills
- Expected: ✅ Shows snackbar

**TC6.4: Play/Pause Button**
- Tap play/pause button
- Expected: ✅ Toggles between play and pause icons
- Expected: ✅ Music pauses/resumes

**TC6.5: Progress Bar**
- Watch progress bar
- Expected: ✅ Fills from left to right
- Expected: ✅ Updates smoothly

**TC6.6: Tap to Expand**
- Tap anywhere on mini player
- Expected: ✅ Opens Now Playing screen (full screen)

---

## 7. Now Playing Screen Testing

### Test Cases

**TC7.1: Screen Load**
- Tap mini player to open
- Expected: ✅ Shows large album art (280x280)
- Expected: ✅ Shows gradient background
- Expected: ✅ Shows track title and artist
- Expected: ✅ Shows all controls

**TC7.2: Back Button**
- Tap back arrow
- Expected: ✅ Returns to previous screen
- Expected: ✅ Mini player still visible

**TC7.3: Like Button**
- Tap heart icon
- Expected: ✅ Toggles liked state
- Expected: ✅ Shows snackbar

**TC7.4: More Options**
- Tap three-dot menu
- Expected: ✅ Shows action sheet

**TC7.5: Progress Slider**
- Drag slider left/right
- Expected: ✅ Seeks to that position
- Expected: ✅ Time updates
- Watch slider move
- Expected: ✅ Auto-advances as music plays

**TC7.6: Time Display**
- Expected: ✅ Shows current time (e.g., "1:23")
- Expected: ✅ Shows total duration (e.g., "3:42")
- Expected: ✅ Updates every second

**TC7.7: Play/Pause**
- Tap large play/pause button
- Expected: ✅ Toggles playback
- Expected: ✅ Icon changes
- Expected: ✅ Progress stops/resumes

**TC7.8: Previous Track**
- Tap previous button
- Expected: ✅ Restarts current track (if >5% played)
- Tap again quickly
- Expected: ✅ Goes to previous track

**TC7.9: Next Track**
- Tap next button
- Expected: ✅ Advances to next track
- Expected: ✅ Progress resets to 0
- Expected: ✅ Album art updates

**TC7.10: Shuffle**
- Tap shuffle button
- Expected: ✅ Button highlights
- Expected: ✅ Shows snackbar
- Tap next
- Expected: ✅ Plays random track (if shuffle works)

**TC7.11: Repeat**
- Tap repeat button
- Expected: ✅ Button highlights
- Expected: ✅ Shows snackbar
- Let track finish
- Expected: ✅ Restarts same track

**TC7.12: Auto-Advance**
- Let track play to end
- Expected: ✅ Automatically plays next track
- Expected: ✅ Progress resets
- Expected: ✅ UI updates

**TC7.13: Devices Button**
- Tap devices icon
- Expected: ✅ Shows available devices action sheet

**TC7.14: Share Button**
- Tap share icon
- Expected: ✅ Shows "Link copied!" snackbar

**TC7.15: Queue Button**
- Tap queue icon
- Expected: ✅ Shows upcoming tracks action sheet

**TC7.16: Playing From Indicator**
- Expected: ✅ Shows "Playing from Inner Bloom" (or current playlist)

---

## 8. Sidebar/Drawer Testing

### Test Cases

**TC8.1: Open Drawer**
- Tap menu icon (top left)
- Expected: ✅ Drawer slides in from left
- Expected: ✅ Shows rounded right corners

**TC8.2: Profile Section**
- Expected: ✅ Shows "Haseeb" name
- Expected: ✅ Shows "Premium" badge
- Expected: ✅ Shows gradient background

**TC8.3: Account Section**
- Tap "Artist Profile"
- Expected: ✅ Opens artist screen
- Tap "Upgrade to Premium"
- Expected: ✅ Shows snackbar
- Tap "Settings"
- Expected: ✅ Shows settings action sheet

**TC8.4: Playlists Section**
- Expected: ✅ Shows 5 playlists
- Tap any playlist
- Expected: ✅ Starts playing playlist
- Expected: ✅ Drawer closes

**TC8.5: Logout**
- Tap "Logout"
- Expected: ✅ Shows confirmation dialog
- Tap "Cancel"
- Expected: ✅ Dialog closes, stays logged in
- Tap "Logout" again, then "Logout" in dialog
- Expected: ✅ Returns to login screen

---

## 9. Bottom Navigation Testing

### Test Cases

**TC9.1: Tab Switching**
- Tap Home tab
- Expected: ✅ Shows Home screen
- Expected: ✅ Tab highlights
- Tap Search tab
- Expected: ✅ Shows Search screen
- Expected: ✅ Tab highlights
- Tap Library tab
- Expected: ✅ Shows Library screen
- Expected: ✅ Tab highlights

**TC9.2: Animation**
- Switch between tabs
- Expected: ✅ Smooth fade transition (280ms)
- Expected: ✅ Tab indicator animates

**TC9.3: Persistence**
- Play a track
- Switch tabs
- Expected: ✅ Music continues playing
- Expected: ✅ Mini player visible on all tabs

---

## 10. Audio Playback Testing

### Test Cases

**TC10.1: Play Audio File**
- Ensure MP3 files are in `assets/music/`
- Play any track
- Expected: ✅ Audio plays from speakers
- Expected: ✅ Progress updates in real-time

**TC10.2: Pause/Resume**
- Pause playback
- Expected: ✅ Audio stops
- Resume playback
- Expected: ✅ Audio continues from same position

**TC10.3: Seek**
- Drag progress slider
- Expected: ✅ Audio jumps to that position
- Expected: ✅ Playback continues from new position

**TC10.4: Track Completion**
- Let track play to end
- Expected: ✅ Automatically plays next track
- Expected: ✅ No gap between tracks

**TC10.5: Repeat Mode**
- Enable repeat
- Let track finish
- Expected: ✅ Same track restarts

**TC10.6: Multiple Tracks**
- Play playlist with multiple tracks
- Expected: ✅ Each track plays correctly
- Expected: ✅ Transitions smoothly

**TC10.7: Fallback Mode**
- Remove MP3 files temporarily
- Play track
- Expected: ✅ Simulated playback works
- Expected: ✅ Progress still updates
- Expected: ✅ No crashes

---

## 11. Performance Testing

### Test Cases

**TC11.1: App Launch**
- Launch app
- Expected: ✅ Loads in <3 seconds
- Expected: ✅ No lag or stuttering

**TC11.2: Screen Transitions**
- Navigate between screens
- Expected: ✅ Smooth animations
- Expected: ✅ No frame drops

**TC11.3: Scrolling**
- Scroll through long lists
- Expected: ✅ Smooth 60fps scrolling
- Expected: ✅ No jank

**TC11.4: Memory Usage**
- Play multiple tracks
- Switch screens frequently
- Expected: ✅ No memory leaks
- Expected: ✅ App remains responsive

**TC11.5: Audio Performance**
- Play track while scrolling
- Expected: ✅ Audio doesn't stutter
- Expected: ✅ UI remains smooth

---

## 12. Edge Cases Testing

### Test Cases

**TC12.1: Empty Queue**
- Clear all tracks (if possible)
- Expected: ✅ App doesn't crash
- Expected: ✅ Shows appropriate message

**TC12.2: Rapid Button Presses**
- Rapidly tap play/pause
- Expected: ✅ No crashes
- Expected: ✅ State updates correctly

**TC12.3: Rapid Track Changes**
- Quickly tap next multiple times
- Expected: ✅ Cycles through tracks
- Expected: ✅ No audio glitches

**TC12.4: Seek to End**
- Seek slider to 100%
- Expected: ✅ Plays next track
- Expected: ✅ No crash

**TC12.5: Network Issues (Web)**
- Disconnect internet (if using web)
- Expected: ✅ Local assets still work
- Expected: ✅ Shows appropriate errors for network features

---

## 13. UI/UX Testing

### Test Cases

**TC13.1: Colors and Theme**
- Check all screens
- Expected: ✅ Consistent dark theme
- Expected: ✅ Purple accent color throughout
- Expected: ✅ Good contrast for readability

**TC13.2: Typography**
- Check text sizes
- Expected: ✅ Readable on all screens
- Expected: ✅ Proper hierarchy (titles > body > captions)

**TC13.3: Icons**
- Check all icons
- Expected: ✅ Clear and recognizable
- Expected: ✅ Consistent style

**TC13.4: Spacing**
- Check padding and margins
- Expected: ✅ Consistent spacing
- Expected: ✅ Not too cramped or too sparse

**TC13.5: Gradients**
- Check gradient backgrounds
- Expected: ✅ Smooth transitions
- Expected: ✅ Visually appealing

**TC13.6: Cover Art**
- Check generated cover art
- Expected: ✅ Unique for each track
- Expected: ✅ Visually interesting
- Expected: ✅ Consistent style

---

## 14. Accessibility Testing

### Test Cases

**TC14.1: Touch Targets**
- Tap all buttons
- Expected: ✅ All buttons are easily tappable
- Expected: ✅ Minimum 44x44 touch target

**TC14.2: Contrast**
- Check text on backgrounds
- Expected: ✅ Sufficient contrast for readability

**TC14.3: Feedback**
- Perform actions
- Expected: ✅ Visual feedback for all interactions
- Expected: ✅ Snackbars for important actions

---

## 15. Cross-Platform Testing

### Web (Chrome)

```bash
flutter run -d chrome
```

- [ ] All features work
- [ ] Audio plays correctly
- [ ] No console errors
- [ ] Responsive layout

### Android

```bash
flutter run -d android
```

- [ ] All features work
- [ ] Audio plays correctly
- [ ] Back button works
- [ ] Notifications work (if implemented)

### iOS (if available)

```bash
flutter run -d ios
```

- [ ] All features work
- [ ] Audio plays correctly
- [ ] Gestures work
- [ ] Looks native

---

## Bug Reporting Template

When you find a bug, report it like this:

```
**Bug Title:** [Short description]

**Steps to Reproduce:**
1. Go to...
2. Click on...
3. See error

**Expected Behavior:**
[What should happen]

**Actual Behavior:**
[What actually happens]

**Screenshots:**
[If applicable]

**Environment:**
- Platform: [Web/Android/iOS]
- Flutter version: [Run: flutter --version]
- Device: [Browser/Phone model]
```

---

## Testing Checklist Summary

### Critical Features (Must Work)
- [ ] Login
- [ ] Home screen loads
- [ ] Search works
- [ ] Library displays
- [ ] Music plays
- [ ] Play/pause works
- [ ] Next/previous works
- [ ] Mini player visible
- [ ] Now Playing opens
- [ ] Navigation works

### Important Features (Should Work)
- [ ] Like/unlike tracks
- [ ] Follow/unfollow artists
- [ ] Search filters
- [ ] Recent searches
- [ ] Shuffle mode
- [ ] Repeat mode
- [ ] Seek/scrub
- [ ] Auto-advance
- [ ] Sidebar drawer
- [ ] Logout

### Nice-to-Have Features (Good if Working)
- [ ] Smooth animations
- [ ] Snackbar notifications
- [ ] Action sheets
- [ ] Confirmation dialogs
- [ ] Cover art generation
- [ ] Gradient backgrounds
- [ ] Custom artist portrait

---

## Automated Testing (Future)

### Unit Tests

```dart
// test/controller_test.dart
test('playTrack updates current track', () {
  final controller = AppController();
  final track = popularTracks.first;
  controller.playTrack(track);
  expect(controller.currentTrack, equals(track));
});
```

### Widget Tests

```dart
// test/widgets/mini_player_test.dart
testWidgets('Mini player shows track info', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.text('Midnight Echoes'), findsOneWidget);
});
```

### Integration Tests

```bash
flutter test integration_test/app_test.dart
```

---

## Performance Benchmarks

### Target Metrics

- **App Launch:** <3 seconds
- **Screen Transition:** <300ms
- **Audio Start:** <500ms
- **Seek Response:** <100ms
- **Frame Rate:** 60fps
- **Memory Usage:** <200MB

---

## Final Checklist

Before considering testing complete:

- [ ] All critical features tested
- [ ] All important features tested
- [ ] No crashes found
- [ ] Audio playback works
- [ ] UI looks good
- [ ] Performance is smooth
- [ ] Tested on at least one platform
- [ ] All bugs documented
- [ ] Ready for demo/presentation

---

**Happy Testing! 🎉**

If you find any issues, refer to the bug reporting template above.
