import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/validators.dart';

void main() {
  group('isValidOtp', () {
    test('accepts exactly six digits', () {
      expect(isValidOtp('123456'), isTrue);
      expect(isValidOtp('000000'), isTrue); // valid format; the service rejects it
    });
    test('rejects anything else', () {
      expect(isValidOtp(''), isFalse);
      expect(isValidOtp('12345'), isFalse);
      expect(isValidOtp('1234567'), isFalse);
      expect(isValidOtp('12a456'), isFalse);
      expect(isValidOtp(' 123456'), isFalse);
    });
  });

  group('validateUpload', () {
    test('accepts JPG, PNG and PDF up to 5 MB, any case', () {
      expect(validateUpload(fileName: 'passport.jpg', sizeBytes: 1000), isNull);
      expect(validateUpload(fileName: 'passport.JPEG', sizeBytes: 1000), isNull);
      expect(validateUpload(fileName: 'id.png', sizeBytes: maxUploadBytes), isNull);
      expect(validateUpload(fileName: 'scan.PDF', sizeBytes: 1000), isNull);
    });
    test('rejects other types', () {
      expect(validateUpload(fileName: 'photo.heic', sizeBytes: 1000), UploadProblem.wrongType);
      expect(validateUpload(fileName: 'noextension', sizeBytes: 1000), UploadProblem.wrongType);
    });
    test('rejects files over 5 MB and empty files', () {
      expect(validateUpload(fileName: 'big.pdf', sizeBytes: maxUploadBytes + 1), UploadProblem.tooLarge);
      expect(validateUpload(fileName: 'empty.png', sizeBytes: 0), UploadProblem.empty);
    });
    test('every problem has a message', () {
      for (final p in UploadProblem.values) {
        expect(uploadProblemMessage(p), isNotEmpty);
      }
    });
  });
}
