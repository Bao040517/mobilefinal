import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service to communicate with the Spring Boot backend.
class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';

  /// Register a new account with nickname + password.
  static Future<Map<String, dynamic>?> register(
    String nickname,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/players/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nickname': nickname, 'password': password}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        return {'error': error['error'] ?? 'Lỗi không xác định'};
      }
    } catch (e) {
      return {'error': 'Không kết nối được server'};
    }
  }

  /// Login with nickname + password.
  static Future<Map<String, dynamic>?> login(
    String nickname,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/players/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nickname': nickname, 'password': password}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        return {'error': error['error'] ?? 'Sai thông tin đăng nhập'};
      }
    } catch (e) {
      return {'error': 'Không kết nối được server'};
    }
  }

  /// Submit score after game over.
  static Future<bool> submitScore({
    required int playerId,
    required int score,
    int linesCleared = 0,
    int blocksPlaced = 0,
    int durationSeconds = 0,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/scores/submit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'playerId': playerId,
          'score': score,
          'linesCleared': linesCleared,
          'blocksPlaced': blocksPlaced,
          'durationSeconds': durationSeconds,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get top N leaderboard.
  static Future<List<Map<String, dynamic>>> getLeaderboard({
    int limit = 50,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/leaderboard/top?limit=$limit'),
      );
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(jsonDecode(response.body));
      }
    } catch (e) {
      // Server not available
    }
    return [];
  }

  /// Get player stats (rank, total games, best score, avg score, highScore).
  static Future<Map<String, dynamic>?> getPlayerStats(int playerId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/$playerId/stats'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      // Server not available
    }
    return null;
  }

  /// Get overview stats (totalPlayers, totalGames).
  static Future<Map<String, dynamic>?> getOverviewStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stats/overview'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      // Server not available
    }
    return null;
  }
}
