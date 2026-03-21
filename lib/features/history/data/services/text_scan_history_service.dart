import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TextScanHistoryItem {
  final String text;
  final int type;
  final String model;
  final DateTime scannedAt;

  const TextScanHistoryItem({
    required this.text,
    required this.type,
    required this.model,
    required this.scannedAt,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'type': type,
    'model': model,
    'scannedAt': scannedAt.toIso8601String(),
  };

  factory TextScanHistoryItem.fromJson(Map<String, dynamic> json) =>
      TextScanHistoryItem(
        text: json['text'] as String? ?? '',
        type: json['type'] as int? ?? 0,
        model: json['model'] as String? ?? '',
        scannedAt: DateTime.parse(json['scannedAt'] as String),
      );
}

class TextScanHistoryService {
  static const _key = 'text_scan_danger_history';
  static const _maxSize = 100;

  static TextScanHistoryService? _instance;
  static TextScanHistoryService get instance =>
      _instance ??= TextScanHistoryService._();
  TextScanHistoryService._();

  SharedPreferences? _prefs;
  final List<TextScanHistoryItem> _history = [];
  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    final data = _prefs?.getString(_key);
    if (data != null) {
      final list = json.decode(data) as List<dynamic>;
      _history.addAll(list.map((e) => TextScanHistoryItem.fromJson(e as Map<String, dynamic>)));
    }
    _initialized = true;
  }

  Future<void> add(TextScanHistoryItem item) async {
    await _init();
    _history.insert(0, item);
    if (_history.length > _maxSize) _history.removeRange(_maxSize, _history.length);
    await _save();
  }

  Future<List<TextScanHistoryItem>> getAll() async {
    await _init();
    return List.unmodifiable(_history);
  }

  Future<void> remove(int index) async {
    await _init();
    if (index >= 0 && index < _history.length) {
      _history.removeAt(index);
      await _save();
    }
  }

  Future<void> clear() async {
    await _init();
    _history.clear();
    await _save();
  }

  Future<void> _save() async {
    try {
      await _prefs?.setString(_key, json.encode(_history.map((e) => e.toJson()).toList()));
    } catch (e) {
      debugPrint('TextScanHistoryService save error: $e');
    }
  }
}
