import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/validators.dart';
import '../../data/encrypted_image_store.dart';
import '../../domain/models.dart';

/// A capture saved for this flow. [file] is the encrypted copy on disk;
/// [preview] is kept in memory only, for thumbnails.
class Capture {
  const Capture({required this.file, required this.name, required this.isPdf, required this.sizeBytes, this.preview});

  final File file;
  final String name;
  final bool isPdf;
  final int sizeBytes;
  final Uint8List? preview;
}

/// State shared by every step of flow B (document, liveness, review).
///
/// Captures are encrypted before they touch the disk and deleted on submit,
/// or when the flow is closed early (this controller is disposed with the
/// flow's first route).
class IdentityFlowController extends ChangeNotifier {
  IdentityFlowController({
    required EncryptedImageStore store,
    required Future<void> Function() onSubmitted,
    this.uploadDelay = const Duration(milliseconds: 1500),
  }) : _store = store,
       _onSubmitted = onSubmitted;

  final EncryptedImageStore _store;
  final Future<void> Function() _onSubmitted;
  final Duration uploadDelay;

  DocumentType _type = DocumentType.passport;
  Capture? _document;
  Capture? _selfie;
  bool _consent = false;
  bool _saving = false;
  bool _submitting = false;
  bool _submitted = false;
  String? _uploadError;
  bool _disposed = false;

  DocumentType get documentType => _type;
  Capture? get document => _document;
  Capture? get selfie => _selfie;
  bool get consent => _consent;
  bool get saving => _saving;
  bool get submitting => _submitting;
  bool get submitted => _submitted;
  String? get uploadError => _uploadError;
  bool get canSubmit => _document != null && _selfie != null && _consent && !_submitting;

  Future<void> setDocumentType(DocumentType type) async {
    if (type == _type) return;
    _type = type;
    _uploadError = null;
    // A photo of a passport is no longer valid once "National ID" is picked.
    final old = _document;
    _document = null;
    _notify();
    await _store.delete(old?.file);
  }

  /// Saves a camera capture of the document.
  Future<void> saveDocumentPhoto(Uint8List bytes) => _saveDocument(bytes, name: 'document.jpg', isPdf: false);

  /// Validates and saves an uploaded file. Returns false (and sets
  /// [uploadError]) if the file is the wrong type or too large.
  Future<bool> uploadDocument({required String fileName, required int sizeBytes, required Uint8List? bytes}) async {
    final problem = validateUpload(fileName: fileName, sizeBytes: sizeBytes);
    if (problem != null || bytes == null) {
      _uploadError = uploadProblemMessage(problem ?? UploadProblem.empty);
      _notify();
      return false;
    }
    await _saveDocument(bytes, name: fileName, isPdf: isPdf(fileName));
    return true;
  }

  Future<void> _saveDocument(Uint8List bytes, {required String name, required bool isPdf}) async {
    _saving = true;
    _uploadError = null;
    _notify();
    await _store.delete(_document?.file);
    final file = await _store.save('document_${DateTime.now().microsecondsSinceEpoch}', bytes);
    _document = Capture(file: file, name: name, isPdf: isPdf, sizeBytes: bytes.length, preview: isPdf ? null : bytes);
    _saving = false;
    _notify();
  }

  Future<void> retakeDocument() async {
    await _store.delete(_document?.file);
    _document = null;
    _consent = false;
    _notify();
  }

  Future<void> saveSelfie(Uint8List bytes) async {
    await _store.delete(_selfie?.file);
    final file = await _store.save('selfie_${DateTime.now().microsecondsSinceEpoch}', bytes);
    _selfie = Capture(file: file, name: 'selfie.jpg', isPdf: false, sizeBytes: bytes.length, preview: bytes);
    _notify();
  }

  Future<void> retakeSelfie() async {
    await _store.delete(_selfie?.file);
    _selfie = null;
    _consent = false;
    _notify();
  }

  void setConsent(bool value) {
    _consent = value;
    _notify();
  }

  /// Simulates the upload, then deletes every local capture.
  Future<void> submit() async {
    if (!canSubmit) return;
    _submitting = true;
    _notify();
    await Future<void>.delayed(uploadDelay);
    await _store.deleteAll();
    _document = null;
    _selfie = null;
    _submitted = true;
    _submitting = false;
    await _onSubmitted();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    // Abandoned (or finished): make sure nothing is left on the phone.
    _store.deleteAll();
    super.dispose();
  }
}
