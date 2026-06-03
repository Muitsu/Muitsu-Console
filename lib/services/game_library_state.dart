import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/profile.dart';
import '../models/game.dart';

class GameLibraryState extends ChangeNotifier {
  List<Profile> _profiles = [];
  Profile? _currentProfile;
  List<Game> _games = [];
  bool _isInitialized = false;
  String? _appDir;

  List<Profile> get profiles => _profiles;
  Profile? get currentProfile => _currentProfile;
  List<Game> get games => _games;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    final dir = await getApplicationSupportDirectory();
    _appDir = '${dir.path}/game_library';
    await Directory(_appDir!).create(recursive: true);

    await _loadProfiles();
    await _loadLastProfile();
    _isInitialized = true;
    notifyListeners();
  }

  Future<String> get _profilesPath async => '$_appDir/profiles.json';
  Future<String> _gamesPath(String profileId) async =>
      '$_appDir/games_$profileId.json';

  Future<void> _loadProfiles() async {
    final file = File(await _profilesPath);
    if (await file.exists()) {
      final content = await file.readAsString();
      final list = jsonDecode(content) as List;
      _profiles = list.map((e) => Profile.fromJson(e)).toList();
    }
  }

  Future<void> _saveProfiles() async {
    final file = File(await _profilesPath);
    await file.writeAsString(
      jsonEncode(_profiles.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _loadLastProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileId = prefs.getString('last_profile_id');
    if (profileId != null) {
      _currentProfile = _profiles.where((p) => p.id == profileId).firstOrNull;
    }
  }

  Future<void> _saveLastProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentProfile != null) {
      await prefs.setString('last_profile_id', _currentProfile!.id);
    } else {
      await prefs.remove('last_profile_id');
    }
  }

  Future<void> loadGames() async {
    if (_currentProfile == null) return;
    final file = File(await _gamesPath(_currentProfile!.id));
    if (await file.exists()) {
      final content = await file.readAsString();
      final list = jsonDecode(content) as List;
      _games = list.map((e) => Game.fromJson(e)).toList();
    } else {
      _games = [];
    }
    notifyListeners();
  }

  Future<void> _saveGames() async {
    if (_currentProfile == null) return;
    final file = File(await _gamesPath(_currentProfile!.id));
    await file.writeAsString(
      jsonEncode(_games.map((e) => e.toJson()).toList()),
    );
  }

  Future<Profile> createProfile(String name, {String color = '#0070D1'}) async {
    final profile = Profile(
      id: const Uuid().v4(),
      name: name,
      avatarColor: color,
    );
    _profiles.add(profile);
    await _saveProfiles();
    notifyListeners();
    return profile;
  }

  Future<void> updateProfile(Profile updated) async {
    final idx = _profiles.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _profiles[idx] = updated;
      if (_currentProfile?.id == updated.id) {
        _currentProfile = updated;
      }
      await _saveProfiles();
      notifyListeners();
    }
  }

  Future<void> deleteProfile(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    if (_currentProfile?.id == id) {
      _currentProfile = null;
      await _saveLastProfile();
    }
    // Delete games file
    try {
      final file = File(await _gamesPath(id));
      if (await file.exists()) await file.delete();
    } catch (_) {}
    await _saveProfiles();
    notifyListeners();
  }

  Future<void> selectProfile(Profile profile) async {
    _currentProfile = profile;
    await _saveLastProfile();
    await loadGames();
  }

  Future<void> addGame(Game game) async {
    _games.add(game);
    await _saveGames();
    notifyListeners();
  }

  Future<void> updateGame(Game updated) async {
    final idx = _games.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      _games[idx] = updated;
      await _saveGames();
      notifyListeners();
    }
  }

  Future<void> deleteGame(String id) async {
    _games.removeWhere((g) => g.id == id);
    await _saveGames();
    notifyListeners();
  }

  Future<void> updatePlayTime(String gameId, int additionalMinutes) async {
    final idx = _games.indexWhere((g) => g.id == gameId);
    if (idx != -1) {
      _games[idx] = _games[idx].copyWith(
        lastPlayed: DateTime.now(),
        playTimeMinutes: _games[idx].playTimeMinutes + additionalMinutes,
      );
      await _saveGames();
      notifyListeners();
    }
  }

  Future<String> copyImageToAppDir(String sourcePath) async {
    final imagesDir = Directory('$_appDir/images');
    await imagesDir.create(recursive: true);
    final fileName = '${const Uuid().v4()}_${sourcePath.split('/').last}';
    final destPath = '${imagesDir.path}/$fileName';
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> logout() async {
    _currentProfile = null;
    _games = [];
    await _saveLastProfile();
    notifyListeners();
  }
}
