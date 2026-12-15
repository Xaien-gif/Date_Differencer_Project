// V2.4 persistence (Zone 3 only) over `shared_preferences`: two
// JSON blobs (settings + interrupted batch) plus one small integer
// key for the batch progress prefix, rewritten on every export
// progress event without rewriting the whole snapshot. Every
// operation is best-effort: storage failures are swallowed so the
// UI never crashes over recovery bookkeeping. URIs stay in private
// app storage and are never logged.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'recovery_models.dart';

class RecoveryStore {
  static const settingsKey = 'v24_settings_json';
  static const batchKey = 'v24_batch_json';
  static const progressKey = 'v24_batch_completed';

  Future<AppSettings?> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(settingsKey);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return AppSettings.fromMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(settingsKey, jsonEncode(settings.toMap()));
    } catch (_) {
      // Best-effort: a failed save must never break the current UI.
    }
  }

  /// The saved interrupted batch, if any. The small progress key
  /// wins over the count inside the snapshot because it is updated
  /// per finished item during an export.
  Future<InterruptedBatch?> loadBatch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(batchKey);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final batch =
          InterruptedBatch.tryFromMap(Map<String, dynamic>.from(decoded));
      if (batch == null) return null;
      final progress = prefs.getInt(progressKey);
      if (progress != null) {
        batch.completedCount = progress.clamp(0, batch.total);
      }
      return batch;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBatch(InterruptedBatch batch) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(batchKey, jsonEncode(batch.toMap()));
      await prefs.setInt(progressKey, batch.completedCount);
    } catch (_) {
      // Best-effort, see saveSettings.
    }
  }

  /// Per-item progress during export: touches only the small key.
  Future<void> updateBatchProgress(int completedCount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(progressKey, completedCount);
    } catch (_) {
      // Best-effort, see saveSettings.
    }
  }

  Future<void> clearBatch() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(batchKey);
      await prefs.remove(progressKey);
    } catch (_) {
      // Best-effort, see saveSettings.
    }
  }
}
