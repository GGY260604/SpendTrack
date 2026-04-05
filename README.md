# 📱 SpendTrack – Flutter Daily Expense Tracker

## 🎯 Project Goal

SpendTrack is a **small but complete Flutter application** built to practice:

- Clean project architecture
- Firebase Authentication
- Firestore database integration
- Provider state management
- Responsive and overflow-safe UI
- Feature scalability

This project is not just about building an expense tracker — it is designed to help understand how to structure a real-world Flutter application properly.

---

# 🚀 Core Features

## 🔐 Authentication
- Sign in with Email/Password
- Sign up new account
- Anonymous (Guest) login
- Upgrade Guest → Email account
- Proper sign out (navigation stack cleared)
- Account information page

## 💰 Spending Management
- Add spending
- Edit spending
- Delete spending
- Category-based classification
- Date selection
- Real-time Firestore sync

## 📊 Data & Analysis
- Monthly total calculation
- Category breakdown
- Stats page
- Budget tracking
- Budget progress indicator

## ⚙ Settings
- Theme mode (System / Light / Dark)
- Monthly budget configuration
- Export CSV
- Clear all data (developer tool)

---

# 🧠 Key Concepts & Takeaways

---

## 1️⃣ Clean Architecture Separation

We separate responsibilities clearly:

```
UI (pages/) → State (providers) → Repository → Service → Firebase/Local
```

This allows:

- Easy replacement of backend
- Easier testing
- Scalability
- Cleaner code maintenance

---

## 2️⃣ Repository Pattern (Database Management)

### Why?

To abstract data source (Firestore or local storage).

### Example: SpendingRepository

```dart
abstract class SpendingRepository {
  Stream<List<Spending>> watchAll();
  Future<void> add(Spending spending);
  Future<void> update(Spending spending);
  Future<void> delete(String id);
}
```

This allows switching between:

- `FirestoreSpendingRepository`
- `LocalSpendingRepository`

Without changing UI logic.

---

## 3️⃣ Firestore Structure Design

Data is structured per-user:

```
users/{uid}/spendings/{spendingId}
users/{uid}/settings/app
```

This ensures:
- User isolation
- Secure data ownership
- Clean scalability

---

## 4️⃣ Auth Gate (Authentication Control)

We use `AuthGate` to control navigation.

```dart
if (!auth.isSignedIn) {
  Future.microtask(() {
    context.read<SpendingProvider>().stop();
  });
  return const SignInPage();
}

Future.microtask(() {
  context.read<SpendingProvider>().start();
});
return signedInChild;
```

### Why this is important:

- Automatically starts Firestore stream when logged in
- Stops stream when logged out
- Prevents data leak between users
- Avoids calling notifyListeners during build

---

## 5️⃣ Preventing UI Overflow

### Pattern used throughout the app:

```dart
SafeArea(
  child: SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ...
      ),
    ),
  ),
)
```

### Why this is valuable:

- Prevents keyboard overflow
- Prevents layout breaking on small screens
- Keeps layout centered on large screens
- Ensures responsive design

---

## 6️⃣ Controlled Dropdown with Icons (Advanced UI)

```dart
DropdownButtonFormField<String>(
  value: _categoryId,
  isExpanded: true,
  items: defaultCategories.map((c) {
    return DropdownMenuItem<String>(
      value: c.id,
      child: Row(
        children: [
          Icon(iconFromKey(c.iconKey),
              size: 18,
              color: Color(c.colorValue)),
          const SizedBox(width: 10),
          Text(c.name),
        ],
      ),
    );
  }).toList(),
)
```

### Concepts learned:
- Custom dropdown UI
- Icon mapping
- Using value instead of initialValue
- Preventing overflow using isExpanded

---

## 7️⃣ State Management with Provider

### Example: SpendingProvider

```dart
class SpendingProvider extends ChangeNotifier {
  List<Spending> _all = [];
  bool _isLoading = false;

  Future<void> start() async {
    _sub = _repo.watchAll().listen((items) {
      _all = items;
      notifyListeners();
    });
  }
}
```

### Concepts:
- ChangeNotifier
- Stream listening
- Reactive UI updates
- Separation of business logic from UI

---

## 8️⃣ Hard Reset Navigation After Sign Out

```dart
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(
    builder: (_) => AuthGate(
      signedInChild: const MainShellPage(),
    ),
  ),
  (route) => false,
);
```

### Why this matters:
- Prevents user from navigating back
- Clears navigation stack
- Proper security behavior

---

## 9️⃣ Custom CSV Export (Without External Package)

```dart
String toCsv(List<List<dynamic>> rows) {
  final buffer = StringBuffer();
  for (final row in rows) {
    buffer.writeln(row.join(','));
  }
  return buffer.toString();
}
```

Concept learned:
- Manual CSV formatting
- Avoid dependency issues
- Basic string buffer usage

---

# 📂 lib/ Directory Structure Explained

| Directory | Purpose | Contains |
|------------|---------|----------|
| `core/` | Shared utilities & constants | Formatters, helper functions |
| `models/` | Data models | Spending, Category |
| `pages/` | UI screens | All app screens |
| `pages/home/widgets/` | UI sub-components | Reusable widgets |
| `services/firebase/` | Firebase logic | Auth service, bootstrap |
| `services/local/` | Local storage logic | Local DB helpers |
| `services/repositories/` | Data abstraction layer | Repository implementations |
| `state/` | Provider state management | ChangeNotifier classes |
| `app.dart` | Root widget configuration | Providers + routing |
| `main.dart` | Entry point | Firebase initialization |

---

# 🔮 Future Features to Add

## 📊 Advanced Analytics
- Weekly chart
- Monthly comparison
- Income tracking

## ☁ Cloud Enhancements
- Backup & restore
- Cloud sync indicator
- Multi-device login detection

## 🏷 Category Management
- Add custom categories
- Edit category color/icon
- Delete category

## 🔔 Smart Features
- Spending reminder notification
- Budget exceeded alert
- Daily summary notification

## 📁 Data Features
- Import CSV
- Export PDF report
- Share report

## 🔐 Security
- Biometric login
- PIN lock
- Auto logout timer

---

# 🏁 Final Learning Outcome

After completing this project, you understand:

- Flutter architecture design
- Firebase Authentication lifecycle
- Firestore integration
- State management with Provider
- Responsive UI design
- Real-world navigation handling
- Clean code structuring
- Building scalable mobile apps

---

# 📌 Conclusion

SpendTrack is not just a beginner app.

It demonstrates:

- Proper architecture
- Clean separation of concerns
- Real authentication handling
- Real cloud database usage
- Scalable project structure

This project can now evolve into a production-ready financial tracking app.
