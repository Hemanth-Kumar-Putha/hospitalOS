class SessionManager {

  static bool loggedIn = false;

  static String? username;

  static String? role;

  static int? userId;

  static void login({

    required int userId,
    required String username,
    required String role,

  }) {

    SessionManager.userId = userId;

    SessionManager.username = username;

    SessionManager.role = role;

    loggedIn = true;
  }

  static void logout() {

    userId = null;

    username = null;

    role = null;

    loggedIn = false;
  }
}