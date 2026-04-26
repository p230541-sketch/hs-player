# VibeStream Architecture Documentation 🏗️

## System Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        VibeStream App                        │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────┐      ┌──────────────┐      ┌────────────┐ │
│  │   UI Layer  │ ───> │ State Layer  │ ───> │ Data Layer │ │
│  │  (Screens)  │ <─── │ (Controller) │ <─── │   (Mock)   │ │
│  └─────────────┘      └──────────────┘      └────────────┘ │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Layer Breakdown

### 1. UI Layer (Presentation)

```
lib/screens/
├── login_screen.dart       → Authentication UI
├── home_screen.dart        → Main dashboard
├── search_screen.dart      → Search & browse
├── library_screen.dart     → User's library
├── artist_screen.dart      → Artist profile
└── now_playing_screen.dart → Full player

lib/widgets/
├── bottom_nav.dart         → Navigation bar
├── bottom_player.dart      → Mini player
├── cover_art.dart          → Album art generator
├── feedback.dart           → Snackbars & dialogs
└── sidebar.dart            → Drawer menu
```

**Responsibilities:**
- Display UI components
- Handle user interactions
- Trigger state changes
- Show feedback to user

---

### 2. State Layer (Business Logic)

```
lib/controller.dart
└── AppController (ChangeNotifier)
    ├── Playback state (play/pause/progress)
    ├── Queue management
    ├── User preferences (likes/follows)
    ├── Search state
    └── Navigation state

lib/app_shell.dart
└── AppShell (Main scaffold)
    ├── Bottom navigation
    ├── Sidebar drawer
    ├── Screen routing
    └── Mini player integration
```

**State Management Pattern:**
```dart
// InheritedNotifier pattern
AppScope (InheritedNotifier)
    └── AppController (ChangeNotifier)
        └── notifyListeners() → Rebuilds UI

// Access from widgets
final controller = AppScope.of(context);
controller.playTrack(track);
```

**Responsibilities:**
- Manage app state
- Handle business logic
- Coordinate between UI and data
- Notify UI of changes

---

### 3. Data Layer

```
lib/models.dart
├── Track          → Song data model
├── Playlist       → Playlist data model
├── CategoryTile   → Category data model
└── RecentSearch   → Search history model

lib/data.dart
├── recentlyPlayed    → Mock playlists
├── madeForYou        → Mock recommendations
├── sidebarPlaylists  → Mock user playlists
├── recentSearches    → Mock search history
├── browseCategories  → Mock categories
├── popularTracks     → Mock artist tracks
└── playlistTracks    → Mock playlist content
```

**Responsibilities:**
- Define data structures
- Provide mock data
- (Future: API integration)

---

## Component Architecture

### Main App Flow

```
main.dart
    └── VibeStreamApp (StatefulWidget)
        ├── AppController (created)
        ├── AppScope (provides controller)
        └── AnimatedSwitcher
            ├── LoginScreen (if not logged in)
            └── AppShell (if logged in)
                ├── AppBar
                ├── Drawer (Sidebar)
                ├── Body (Current screen)
                └── BottomNavigationBar
                    ├── MiniPlayer
                    └── AppBottomNav
```

### Screen Navigation

```
AppShell
    ├── index = 0 → HomeScreen
    ├── index = 1 → SearchScreen
    ├── index = 2 → LibraryScreen
    └── showArtist → ArtistScreen

Tap MiniPlayer → NowPlayingScreen (full screen)
```

---

## State Flow Diagram

```
User Action
    ↓
UI Component (Widget)
    ↓
AppController Method
    ↓
Update State
    ↓
notifyListeners()
    ↓
AppScope notifies dependents
    ↓
Widgets rebuild
    ↓
UI Updates
```

### Example: Playing a Track

```
1. User taps track in HomeScreen
   ↓
2. HomeScreen calls: controller.playTrack(track)
   ↓
3. AppController:
   - Updates _currentIndex
   - Sets isPlaying = true
   - Resets progress = 0
   - Starts _ticker timer
   - Calls notifyListeners()
   ↓
4. AppScope notifies all listeners
   ↓
5. MiniPlayer rebuilds with new track
6. NowPlayingScreen rebuilds (if open)
7. UI shows new track playing
```

---

## Data Flow Patterns

### Read Data (Listen to Changes)

```dart
// In widget build method
final controller = AppScope.of(context); // listen: true (default)
final track = controller.currentTrack;
final isPlaying = controller.isPlaying;

// Widget rebuilds when controller changes
```

### Write Data (Trigger Changes)

```dart
// In event handler
final controller = AppScope.of(context, listen: false);
controller.togglePlay(); // Updates state, notifies listeners
```

### One-Time Read (No Rebuild)

```dart
// When you don't need to listen to changes
final controller = AppScope.of(context, listen: false);
final track = controller.currentTrack;
```

---

## Widget Tree Structure

```
MaterialApp
└── AppScope (InheritedNotifier)
    └── AnimatedSwitcher
        └── Scaffold (AppShell)
            ├── AppBar
            │   ├── Leading (Menu button)
            │   ├── Title
            │   └── Actions (Notifications)
            │
            ├── Drawer (Sidebar)
            │   ├── Brand
            │   ├── Profile
            │   ├── Account section
            │   ├── Playlists section
            │   └── Logout
            │
            ├── Body (Container with gradient)
            │   └── AnimatedSwitcher
            │       └── Current Screen
            │           ├── HomeScreen
            │           ├── SearchScreen
            │           ├── LibraryScreen
            │           └── ArtistScreen
            │
            └── BottomNavigationBar (Column)
                ├── MiniPlayer
                │   ├── Cover art
                │   ├── Track info
                │   ├── Like button
                │   ├── Play/pause button
                │   └── Progress bar
                │
                └── AppBottomNav
                    ├── Home tab
                    ├── Search tab
                    └── Library tab
```

---

## Theme System Architecture

```
lib/theme.dart
├── AppColors (static class)
│   ├── Background colors
│   ├── Surface colors
│   ├── Primary colors
│   ├── Text colors
│   └── Gradients
│
└── buildAppTheme() → ThemeData
    ├── ColorScheme
    ├── TextTheme
    ├── IconTheme
    └── Component themes
```

**Usage:**
```dart
// In widgets
Container(
  color: AppColors.surface,
  child: Text(
    'Hello',
    style: Theme.of(context).textTheme.titleLarge,
  ),
)
```

---

## Playback System Architecture

```
AppController
├── _queue: List<Track>           → All tracks in queue
├── _currentIndex: int            → Current track position
├── isPlaying: bool               → Play/pause state
├── progress: double (0.0-1.0)    → Playback progress
├── shuffle: bool                 → Shuffle mode
├── repeat: bool                  → Repeat mode
└── _ticker: Timer                → Progress updater

Methods:
├── playTrack(track)              → Play specific track
├── playList(tracks, startAt)    → Play playlist
├── togglePlay()                  → Play/pause
├── next()                        → Next track
├── prev()                        → Previous track
├── seek(position)                → Seek to position
├── toggleShuffle()               → Toggle shuffle
└── toggleRepeat()                → Toggle repeat
```

**Timer Logic:**
```dart
_ticker = Timer.periodic(Duration(milliseconds: 500), (_) {
  if (!isPlaying) return;
  
  progress += 0.5 / 222.0; // Increment progress
  
  if (progress >= 1.0) {
    progress = 0;
    if (repeat) {
      // Restart current track
    } else {
      next(); // Auto-advance
    }
  }
  
  notifyListeners(); // Update UI
});
```

---

## User Preferences Architecture

```
AppController
├── _likedTracks: Set<String>     → Liked track titles
├── _following: Set<String>       → Followed artist names
└── _recents: List<RecentSearch>  → Search history

Methods:
├── isLiked(title) → bool
├── toggleLike(title)
├── isFollowing(name) → bool
├── toggleFollow(name)
├── addRecentSearch(name, icon)
└── clearRecents()
```

**Storage:**
- Currently: In-memory (session only)
- Future: SharedPreferences or Hive

---

## Navigation Architecture

### Bottom Navigation

```
AppShell._index
├── 0 → HomeScreen
├── 1 → SearchScreen
└── 2 → LibraryScreen

_selectTab(int i) {
  setState(() {
    _index = i;
    _showArtist = false;
  });
}
```

### Modal Navigation

```
Tap MiniPlayer
    ↓
setState(() => _nowPlaying = true)
    ↓
Scaffold body switches to NowPlayingScreen
    ↓
Back button: setState(() => _nowPlaying = false)
```

### Drawer Navigation

```
Sidebar
├── Artist Profile → _openArtist()
├── Playlists → playList()
├── Settings → showActionSheet()
└── Logout → showConfirmDialog()
```

---

## Feedback System Architecture

```
lib/widgets/feedback.dart

showSnack(context, message, icon)
    └── ScaffoldMessenger.showSnackBar()
        └── Floating snackbar with icon

showActionSheet(context, title, actions)
    └── showModalBottomSheet()
        └── List of SheetAction items

showConfirmDialog(context, title, message)
    └── showDialog()
        └── AlertDialog with Cancel/Confirm
```

**Usage Pattern:**
```dart
// Success feedback
showSnack(context, 'Track added to queue', icon: Icons.add);

// Options menu
showActionSheet(
  context,
  title: 'Track Options',
  actions: [
    SheetAction(icon: Icons.add, label: 'Add to queue', onTap: () {}),
    SheetAction(icon: Icons.share, label: 'Share', onTap: () {}),
  ],
);

// Confirmation
final ok = await showConfirmDialog(
  context,
  title: 'Delete playlist?',
  message: 'This cannot be undone.',
  destructive: true,
);
```

---

## Custom Painter Architecture

### Cover Art Generator

```
CoverArt Widget
    └── CustomPaint
        └── _AbstractArtPainter
            ├── Random seed → Deterministic art
            ├── Generate shapes (circles, rects, blobs)
            ├── Add highlights
            └── Add shadows

Algorithm:
1. Use seed for Random()
2. Generate 3-5 random shapes
3. Apply white overlay with varying opacity
4. Add radial gradient highlight
5. Add linear gradient shadow
```

### Artist Portrait Painter

```
ArtistScreen
    └── CustomPaint
        └── _ArtistPortraitPainter
            ├── Draw face (oval)
            ├── Draw hair (path)
            ├── Draw eyes (ovals)
            └── Draw lips (oval)
```

---

## Animation Architecture

### Screen Transitions

```dart
AnimatedSwitcher(
  duration: Duration(milliseconds: 280),
  child: KeyedSubtree(
    key: ValueKey('${_index}_$_showArtist'),
    child: _screen(),
  ),
)
```

### Bottom Nav Animation

```dart
AnimatedContainer(
  duration: Duration(milliseconds: 220),
  curve: Curves.easeOut,
  padding: selected ? EdgeInsets.symmetric(horizontal: 18) : ...,
  decoration: BoxDecoration(
    color: selected ? AppColors.primary.withAlpha(0.18) : ...,
  ),
)
```

### Progress Animation

```dart
Timer.periodic(Duration(milliseconds: 500), (_) {
  progress += 0.5 / 222.0;
  notifyListeners(); // Triggers rebuild
});
```

---

## Error Handling Architecture

### Current Implementation

```dart
// Form validation
validator: (v) => (v == null || !v.contains('@')) 
    ? 'Enter a valid email' 
    : null,

// Null safety
final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
assert(scope != null, 'AppScope not found in context');
return scope!.notifier!;

// Empty states
if (items.isEmpty) {
  return Center(
    child: Text('No items found'),
  );
}
```

### Future Implementation

```dart
// API error handling
try {
  final tracks = await apiService.getTracks();
} catch (e) {
  showSnack(context, 'Failed to load tracks', icon: Icons.error);
}

// Network error handling
if (!await connectivity.hasConnection()) {
  showSnack(context, 'No internet connection');
  return;
}
```

---

## Performance Optimizations

### Current Optimizations

1. **Const Constructors**
   ```dart
   const Text('Hello'); // Reuses widget instance
   ```

2. **Efficient Rebuilds**
   ```dart
   // Only rebuild when needed
   final controller = AppScope.of(context, listen: false);
   ```

3. **Lazy Loading**
   ```dart
   ListView.builder() // Only builds visible items
   ```

4. **Cached Painters**
   ```dart
   @override
   bool shouldRepaint(_AbstractArtPainter old) => old.seed != seed;
   ```

### Future Optimizations

1. **Image Caching**
   ```dart
   CachedNetworkImage(imageUrl: track.coverUrl)
   ```

2. **Pagination**
   ```dart
   // Load more when scrolling
   ```

3. **Debouncing**
   ```dart
   // Debounce search input
   ```

---

## Testing Architecture

### Unit Tests (Future)

```dart
test/
├── controller_test.dart
│   ├── test('playTrack updates state')
│   ├── test('togglePlay changes isPlaying')
│   └── test('next advances to next track')
│
├── models_test.dart
│   └── test('Track model serialization')
│
└── data_test.dart
    └── test('Mock data is valid')
```

### Widget Tests (Future)

```dart
test/widgets/
├── mini_player_test.dart
│   └── testWidgets('Shows current track')
│
└── bottom_nav_test.dart
    └── testWidgets('Switches tabs')
```

### Integration Tests (Future)

```dart
integration_test/
└── app_test.dart
    └── testWidgets('Full user flow')
```

---

## Dependency Graph

```
main.dart
    ↓
app_shell.dart
    ├→ controller.dart
    ├→ theme.dart
    ├→ screens/*.dart
    │   ├→ models.dart
    │   ├→ data.dart
    │   └→ widgets/*.dart
    └→ widgets/*.dart
        ├→ theme.dart
        ├→ controller.dart
        └→ models.dart
```

**No Circular Dependencies** ✅

---

## Build Configuration

### Debug Build
```bash
flutter run --debug
# - Assertions enabled
# - Hot reload enabled
# - DevTools available
# - Larger app size
```

### Release Build
```bash
flutter build apk --release
# - Optimizations enabled
# - Smaller app size
# - No debug info
# - Production ready
```

---

## Summary

### Architecture Strengths
✅ Clean separation of concerns  
✅ Efficient state management  
✅ Reusable components  
✅ Consistent patterns  
✅ Scalable structure  

### Future Enhancements
- Add repository layer for data
- Implement dependency injection
- Add error boundary widgets
- Implement offline-first architecture
- Add analytics layer

---

**This architecture provides a solid foundation for scaling VibeStream into a production app!** 🏗️
