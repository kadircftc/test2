import 'package:admin_web_panel/services/log_service.dart';

class Log {
  final int id;
  final String action;
  final String description;
  final String timestamp;
  final String userName;
  final int userId;

  Log({
    required this.id,
    required this.action,
    required this.description,
    required this.timestamp,
    required this.userName,
    required this.userId,
  });

  factory Log.fromJson(Map<String, dynamic> json) {
    String userName = 'Bilinmiyor';
    int userId = json['userId'] ?? 0;
    
    print('Log.fromJson: Processing JSON for userId: $userId');
    print('Log.fromJson: Raw user data: ${json['user']}');
    
    // Handle both direct user objects and $ref references
    if (json['user'] != null) {
      final userObj = json['user'] is Map<String, dynamic> ? json['user'] : null;
      print('Log.fromJson: Parsed user object: $userObj');
      
      if (userObj != null) {
        if (userObj.containsKey('\$ref')) {
          print('Log.fromJson: Found \$ref, checking cache for userId: $userId');
          // Use cached user information for references
          final cachedUser = LogService.getCachedUser(userId);
          print('Log.fromJson: Cache result for userId $userId: $cachedUser');
          if (cachedUser != null) {
            userName = '${cachedUser['firstName']} ${cachedUser['lastName']} (${cachedUser['username']})';
            print('Log.fromJson: Using cached user info: $userName');
          }
        } else {
          // It's a direct user object
          userName = '${userObj['firstName']} ${userObj['lastName']} (${userObj['username']})';
          print('Log.fromJson: Using direct user info: $userName');
        }
      }
    }

    // Try to get user info from cache if no user object is present or if userName is still unknown
    if (userName == 'Bilinmiyor') {
      print('Log.fromJson: Username still unknown, checking cache again for userId: $userId');
      final cachedUser = LogService.getCachedUser(userId);
      if (cachedUser != null) {
        userName = '${cachedUser['firstName']} ${cachedUser['lastName']} (${cachedUser['username']})';
        print('Log.fromJson: Found user in cache on second attempt: $userName');
      } else {
        print('Log.fromJson: User not found in cache, keeping default name: $userName');
      }
    }

    final log = Log(
      id: json['id'] ?? 0,
      action: json['action'] ?? '',
      description: json['description'] ?? '',
      timestamp: json['timestamp'] ?? '',
      userName: userName,
      userId: userId,
    );

    print('Log.fromJson: Created log object - ID: ${log.id}, User: ${log.userName}, Action: ${log.action}');
    return log;
  }
} 