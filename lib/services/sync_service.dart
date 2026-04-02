// sync_service.dart — Firebase version
// Firestore handles offline persistence natively via Settings(persistenceEnabled: true).
// No manual sync service is needed — Firestore queues writes offline
// and syncs automatically when connectivity is restored.
// See: lib/main.dart → FirebaseFirestore.instance.settings
