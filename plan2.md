# Flutter Garden - Implementation Plan

## ✅ Completed Features

- [x] Firebase Auth (anonymous sign-in)
- [x] Firestore game persistence
- [x] Game creation & join flow
- [x] QR code scanning to join games
- [x] Real-time game state sync
- [x] Game lobby with player list
- [x] Tree planting actions (Widget, Element, Render)
- [x] Event logging to Firestore subcollection
- [x] Live score computation from events
- [x] Admin dashboard with event timeline
- [x] Results/leaderboard screen
- [x] Material 3 theming (light/dark)
- [x] Educational "Flutter Trees" explainer

---

## 🚧 Planned Enhancements

### 1. Timer & Rounds System
**Priority: High**

The `Game` model has `currentRound` and `maxRounds` fields but they're not actively used.

**Tasks:**
- [ ] Add countdown timer widget to game screen
- [ ] Implement round progression logic in `GameService`
- [ ] Show "Round X of Y" indicator during gameplay
- [ ] Auto-advance to next round when timer expires
- [ ] End game automatically after final round

**Files to modify:**
- `lib/services/game_service.dart`
- `lib/providers/game_provider.dart`
- `lib/presentation/screens/game/game_screen.dart`
- `lib/models/game.dart` (add `roundDurationSeconds` field)

---

### 2. QR Code Generation
**Priority: High**

Currently only scanning is supported. Hosts should be able to display a QR code for easy sharing.

**Tasks:**
- [ ] Add `qr_flutter` package to dependencies
- [ ] Create QR code widget component
- [ ] Add "Show QR Code" button in lobby for host
- [ ] Display QR code in a modal/dialog
- [ ] QR should encode the game code or deep link

**Files to modify:**
- `pubspec.yaml`
- `lib/presentation/screens/lobby/lobby_screen.dart`
- `lib/presentation/widgets/game_qr_code.dart` (new)

---

### 3. Garden Visualization
**Priority: Medium**

The `GardenPainter` draws empty plot slots but doesn't show planted trees.

**Tasks:**
- [ ] Pass planted tree events to `GardenPainter`
- [ ] Draw tree icons/emojis in plot cells based on events
- [ ] Differentiate tree types visually (Widget 🌱, Element 🌳, Render 🌲)
- [ ] Add simple animation when a new tree is planted
- [ ] Show player initials or emoji on their trees

**Files to modify:**
- `lib/presentation/widgets/garden_painter.dart`
- `lib/presentation/screens/game/game_screen.dart`

---

### 4. Automatic Navigation on State Changes
**Priority: Medium**

Players must manually navigate when game status changes.

**Tasks:**
- [ ] Listen to game status changes in `GameProvider`
- [ ] Auto-navigate to `/game` when status becomes `playing`
- [ ] Auto-navigate to `/results` when status becomes `finished`
- [ ] Show transition snackbar/toast on navigation

**Files to modify:**
- `lib/providers/game_provider.dart`
- `lib/presentation/screens/lobby/lobby_screen.dart`

---

### 5. Feedback & Polish
**Priority: Low**

Add sensory feedback for better UX.

**Tasks:**
- [ ] Add haptic feedback on tree planting
- [ ] Add success sound effect (optional)
- [ ] Add scale animation on tree action buttons
- [ ] Add confetti animation on results screen for winner
- [ ] Add subtle particle effects in garden

**Files to modify:**
- `lib/presentation/widgets/tree_action_button.dart`
- `lib/presentation/screens/results_screen.dart`
- `pubspec.yaml` (add `confetti` package if needed)

---

### 6. Player Management
**Priority: Low**

Host controls for managing players.

**Tasks:**
- [ ] Add "Remove Player" option for host in lobby
- [ ] Implement `removePlayer()` in `GameService`
- [ ] Add confirmation dialog before removal
- [ ] Show notification to removed player

**Files to modify:**
- `lib/services/game_service.dart`
- `lib/providers/game_provider.dart`
- `lib/presentation/screens/lobby/lobby_screen.dart`

---

### 7. Game History
**Priority: Low**

Persist and display past game results.

**Tasks:**
- [ ] Create `game_history` Firestore collection
- [ ] Save completed games with final scores
- [ ] Add "History" screen to view past games
- [ ] Show player rankings across games (optional leaderboard)

**Files to modify:**
- `lib/services/game_service.dart`
- `lib/router/app_routes.dart`
- `lib/router/app_router.dart`
- `lib/presentation/screens/history/history_screen.dart` (new)

---

### 8. Unit & Widget Tests
**Priority: Low**

Add test coverage for core functionality.

**Tasks:**
- [ ] Add unit tests for `Game`, `Player`, `GameEvent` models
- [ ] Add unit tests for `GameService` methods
- [ ] Add widget tests for key screens
- [ ] Set up CI test pipeline (optional)

**Files to create:**
- `test/models/game_test.dart`
- `test/models/player_test.dart`
- `test/services/game_service_test.dart`
- `test/widgets/tree_action_button_test.dart`

---

## 📦 New Dependencies to Add

```yaml
dependencies:
  qr_flutter: ^4.1.0      # QR code generation
  confetti: ^0.7.0        # Celebration effects (optional)
```

---

## 🎯 Suggested Implementation Order

1. **Timer & Rounds** – Core gameplay feature
2. **QR Code Generation** – Improves onboarding UX
3. **Auto-navigation** – Reduces friction
4. **Garden Visualization** – Visual delight
5. **Feedback & Polish** – Final polish
6. **Player Management** – Host controls
7. **Game History** – Nice-to-have
8. **Tests** – Maintenance & confidence



