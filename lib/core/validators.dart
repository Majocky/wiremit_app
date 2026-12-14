/// Pure validation helpers, shared by controllers and tests.
library;

final _otp = RegExp(r'^\d{6}$');

/// True only for exactly six digits.
bool isValidOtp(String code) => _otp.hasMatch(code);

const int maxUploadBytes = 5 * 1024 * 1024;
const List<String> allowedUploadExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

enum UploadProblem { wrongType, tooLarge, empty }

/// Returns null when the file is acceptable.
UploadProblem? validateUpload({required String fileName, required int sizeBytes}) {
  final dot = fileName.lastIndexOf('.');
  final ext = dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  if (!allowedUploadExtensions.contains(ext)) return UploadProblem.wrongType;
  if (sizeBytes <= 0) return UploadProblem.empty;
  if (sizeBytes > maxUploadBytes) return UploadProblem.tooLarge;
  return null;
}

String uploadProblemMessage(UploadProblem problem) => switch (problem) {
  UploadProblem.wrongType => 'Choose a JPG, PNG or PDF file.',
  UploadProblem.tooLarge => 'That file is over 5 MB. Choose a smaller one or take a photo instead.',
  UploadProblem.empty => "That file looks empty. Choose another one.",
};

bool isPdf(String fileName) => fileName.toLowerCase().endsWith('.pdf');
