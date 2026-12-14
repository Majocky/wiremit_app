import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';

import 'key_value_store.dart';

/// Stores identity captures encrypted with AES-256-GCM.
///
/// * The key is generated once with a secure random source and kept in the
///   [KeyValueStore] (Keychain / Keystore in the app), never on disk.
/// * Each file is `nonce (12 bytes) + ciphertext + MAC (16 bytes)`. A fresh
///   nonce is used for every file; GCM's MAC detects tampering on read.
/// * Plain bytes are never written to disk by this class.
/// * [deleteAll] removes every capture; it runs after submit, when the flow
///   is abandoned, and on app start (in case the app was killed mid-flow).
class EncryptedImageStore {
  EncryptedImageStore({required KeyValueStore keys, Future<Directory> Function()? directory})
    : _keys = keys,
      _directory = directory ?? _defaultDirectory;

  final KeyValueStore _keys;
  final Future<Directory> Function() _directory;
  final AesGcm _aes = AesGcm.with256bits();

  static const _keyName = 'identity_capture_key_v1';
  static const _folder = 'identity_captures';

  static Future<Directory> _defaultDirectory() async => getApplicationSupportDirectory();

  Future<Directory> _captureDir() async {
    final base = await _directory();
    final dir = Directory('${base.path}${Platform.pathSeparator}$_folder');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<SecretKey> _key() async {
    final saved = await _keys.read(_keyName);
    if (saved != null) return SecretKey(base64Decode(saved));
    final key = await _aes.newSecretKey();
    await _keys.write(_keyName, base64Encode(await key.extractBytes()));
    return key;
  }

  /// Encrypts [bytes] and writes them as `<name>.enc`. Returns the file.
  Future<File> save(String name, Uint8List bytes) async {
    final box = await _aes.encrypt(bytes, secretKey: await _key());
    final dir = await _captureDir();
    final file = File('${dir.path}${Platform.pathSeparator}$name.enc');
    await file.writeAsBytes(box.concatenation(), flush: true);
    return file;
  }

  /// Decrypts a file written by [save]. Throws if it was altered.
  Future<Uint8List> read(File file) async {
    final box = SecretBox.fromConcatenation(
      await file.readAsBytes(),
      nonceLength: _aes.nonceLength,
      macLength: _aes.macAlgorithm.macLength,
    );
    final clear = await _aes.decrypt(box, secretKey: await _key());
    return Uint8List.fromList(clear);
  }

  Future<void> delete(File? file) async {
    try {
      if (file != null && await file.exists()) await file.delete();
    } on FileSystemException {
      // Already gone.
    }
  }

  /// Removes every capture in the folder.
  Future<void> deleteAll() async {
    final base = await _directory();
    final dir = Directory('${base.path}${Platform.pathSeparator}$_folder');
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } on FileSystemException {
      // Already gone (e.g. two clean-ups raced). Nothing left to delete.
    }
  }
}
