import 'package:flutter/services.dart';

class StorageService {
  StorageService._();

  static const MethodChannel _channel = MethodChannel('com.muratify.agentspace/storage');

  static Future<bool> saveState(String json) async {
    try {
      final res = await _channel.invokeMethod<bool>('saveState', {'data': json});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> loadState() async {
    try {
      return await _channel.invokeMethod<String>('loadState');
    } catch (_) {
      return null;
    }
  }

  static Future<String?> saveWorkspaceFile(String path, String content) async {
    try {
      return await _channel.invokeMethod<String>(
        'saveWorkspaceFile',
        {'path': path, 'content': content},
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> shareText(String title, String text) async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'shareText',
        {'title': title, 'text': text},
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
