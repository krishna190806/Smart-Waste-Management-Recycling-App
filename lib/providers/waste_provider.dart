// waste_provider.dart — Firebase version
// Data is now fetched directly via FirestoreService real-time streams in each screen.
// A local provider is no longer needed for waste entries.
// See: lib/screens/home_screen.dart → fs.userRequestsStream(uid)
//      lib/screens/admin_screen.dart → fs.allRequestsStream()
