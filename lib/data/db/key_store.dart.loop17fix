import 'dart:math';

import 'package:flutter/services.dart';

/// Where the database encryption key lives.
abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

final RegExp _keyPattern = RegExp(r'^[0-9a-f]{64}$');

bool isValidDatabaseKey(String key) => _keyPattern.hasMatch(key);

String generateDatabaseKey({Random? random}) {
  final Random rng = random ?? Random.secure();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < 32; i++) {
    buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

/// Production [KeyStore] backed by Keychain (iOS) / Keystore (Android).
final class SecureKeyStore implements KeyStore {
  SecureKeyStore({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('field_app/keystore');

  static const String _keyName = 'field_app.db_key.v1';
  final MethodChannel _channel;

  @override
  Future<String?> read() async {
    try {
      final String? raw = await _channel.invokeMethod<String>('read');
      if (raw == null || raw.isEmpty) return null;
      return raw;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String key) async {
    if (!isValidDatabaseKey(key)) {
      throw ArgumentError.value(key.length, 'key.length', 'malformed key');
    }
    await _channel.invokeMethod<void>('write', <String, Object?>{'value': key});
  }

  @override
  Future<void> delete() async {
    await _channel.invokeMethod<void>('delete');
  }
}

/// In-memory [KeyStore] for tests. Never use in production:
/// the key dies with the process.
final class InMemoryKeyStore implements KeyStore {
  InMemoryKeyStore({String? initialKey}) : _key = initialKey;
  String? _key;

  @override
  Future<String?> read() async => _key;

  @override
  Future<void> write(String key) async {
    if (!isValidDatabaseKey(key)) {
      throw ArgumentError.value(key.length, 'key.length', 'malformed key');
    }
    _key = key;
  }

  @override
  Future<void> delete() async => _key = null;
}
