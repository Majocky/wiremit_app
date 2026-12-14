import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/data/encrypted_image_store.dart';
import 'package:wiremit_app/data/key_value_store.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/identity/identity_flow_controller.dart';

void main() {
  late Directory temp;
  late InMemoryKeyValueStore keys;
  late EncryptedImageStore store;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('wm_store_test');
    keys = InMemoryKeyValueStore();
    store = EncryptedImageStore(keys: keys, directory: () async => temp);
  });

  tearDown(() async {
    // A disposed flow controller may still be clearing its captures folder
    // in the background; let that finish, and tolerate the race.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    try {
      if (await temp.exists()) await temp.delete(recursive: true);
    } on FileSystemException {
      // Already partly removed by the background clean-up.
    }
  });

  final plain = Uint8List.fromList(List<int>.generate(4096, (i) => i % 251));

  test('writes ciphertext, never the plain bytes, and reads them back', () async {
    final file = await store.save('doc', plain);
    final onDisk = await file.readAsBytes();
    expect(onDisk, isNot(equals(plain)));
    expect(onDisk.length, plain.length + 12 + 16, reason: 'nonce + ciphertext + MAC');
    expect(await store.read(file), equals(plain));
    expect(keys.values, hasLength(1), reason: 'the key lives in secure storage');
  });

  test('each save uses a fresh nonce', () async {
    final a = await (await store.save('a', plain)).readAsBytes();
    final b = await (await store.save('b', plain)).readAsBytes();
    expect(a.sublist(0, 12), isNot(equals(b.sublist(0, 12))));
  });

  test('a tampered file fails to decrypt', () async {
    final file = await store.save('doc', plain);
    final bytes = await file.readAsBytes();
    bytes[20] ^= 0xFF;
    await file.writeAsBytes(bytes);
    expect(store.read(file), throwsA(anything));
  });

  test('deleteAll removes every capture', () async {
    final a = await store.save('a', plain);
    final b = await store.save('b', plain);
    await store.deleteAll();
    expect(await a.exists(), isFalse);
    expect(await b.exists(), isFalse);
  });

  group('IdentityFlowController', () {
    test('rejects an oversized upload with a message', () async {
      final flow = IdentityFlowController(store: store, onSubmitted: () async {});
      final ok = await flow.uploadDocument(fileName: 'scan.pdf', sizeBytes: 6 * 1024 * 1024, bytes: Uint8List(1));
      expect(ok, isFalse);
      expect(flow.uploadError, contains('5 MB'));
      expect(flow.document, isNull);
      flow.dispose();
    });

    test('submit reports back and deletes every capture', () async {
      var submitted = false;
      final flow = IdentityFlowController(
        store: store,
        onSubmitted: () async => submitted = true,
        uploadDelay: Duration.zero,
      );
      await flow.saveDocumentPhoto(plain);
      await flow.saveSelfie(plain);
      final docFile = flow.document!.file;
      flow.setConsent(true);
      expect(flow.canSubmit, isTrue);
      await flow.submit();
      expect(submitted, isTrue);
      expect(await docFile.exists(), isFalse);
      expect(flow.document, isNull);
      flow.dispose();
    });

    test('changing the document type discards the old photo', () async {
      final flow = IdentityFlowController(store: store, onSubmitted: () async {});
      await flow.saveDocumentPhoto(plain);
      final file = flow.document!.file;
      expect(flow.documentType, DocumentType.passport);
      await flow.setDocumentType(DocumentType.nationalId);
      expect(flow.document, isNull);
      expect(await file.exists(), isFalse);
      flow.dispose();
    });
  });
}
