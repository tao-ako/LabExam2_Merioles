# LabExam2_Merioles

A single-page Flutter to-do list backed by Firebase Cloud Firestore.

## Project structure

```text
lib/
├── main.dart                 # Initializes Flutter and Firebase
├── app.dart                  # MaterialApp and theme
├── models/
│   └── task.dart             # Firestore task model
├── services/
│   └── task_service.dart     # Firestore CRUD operations
├── screens/
│   └── todo_page.dart        # Main screen and UI state
└── widgets/
    ├── edit_task_dialog.dart # Task edit dialog and validation
    └── task_tile.dart        # Reusable task row
```

## Firebase setup

1. Install the Firebase CLI and sign in:

   ```sh
   firebase login
   ```

2. Install the FlutterFire CLI:

   ```sh
   dart pub global activate flutterfire_cli
   ```

   Ensure the Dart pub cache `bin` folder is on your `PATH`.

3. In the project directory, connect the app to your Firebase project:

   ```sh
   flutterfire configure --project=merioleslab2 --platforms=android,ios,web
   ```

   Select an existing Firebase project or create one when prompted. The CLI
   registers the app with Firebase and generates
   `lib/firebase_options.dart`.

4. In the Firebase Console, open **Build → Firestore Database** and create a
   Cloud Firestore database. Choose a location and configure security rules
   appropriate for your lab. Do not leave permissive test rules enabled for a
   production app.

5. Confirm that `lib/firebase_options.dart` was generated. The app initializes
   Firebase using `DefaultFirebaseOptions.currentPlatform`.

6. This project includes collection-scoped lab rules in `firestore.rules`.
   They allow public CRUD only for `/tasks`, validate each task document, and
   expire on **2027-01-03**. Anyone who knows the project ID can access tasks
   before then; replace these rules with authenticated access before production.
   To deploy the included rules, run:

   ```sh
   firebase deploy --only firestore:rules --project merioleslab2
   ```

## Firestore structure

The app uses a top-level collection named `tasks`. Each document has:

| Field | Firestore type | Purpose |
| --- | --- | --- |
| `title` | String | Task description |
| `createdAt` | Timestamp | Creation time, written by the server |

## Run the application

From the project directory:

```sh
flutter pub get
flutter run
```

Run on an Android emulator or device, or an iOS simulator/device with the
platform's development tools installed. Firebase configuration must be
completed first.

## CRUD flow

- **Create:** `TaskService.addTask` writes a trimmed title and server timestamp.
- **Read:** `watchTasks` maps Firestore snapshots to `Task` objects; the screen's
  `StreamBuilder` updates automatically when the collection changes.
- **Update:** The edit dialog submits a trimmed title to `updateTask`.
- **Delete:** A confirmation dialog precedes `deleteTask`.

The screen rejects blank input, clears the add field after a successful write,
and shows loading, empty, and error states.
