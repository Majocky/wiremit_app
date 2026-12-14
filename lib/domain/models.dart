/// Domain models: plain Dart, no JSON and no Flutter.
library;

enum ActivityStatus { pending, paid, failed, cancelled }

enum IdentityStatus { notStarted, inReview, verified }

enum CardStatus { active, frozen }

class Activity {
  const Activity({
    required this.id,
    required this.name,
    required this.amountCents,
    required this.currency,
    required this.date,
    required this.status,
  });

  final String id;
  final String name;

  /// Money is always whole cents, never a double.
  final int amountCents;
  final String currency;
  final DateTime date;
  final ActivityStatus status;
}

class CardInfo {
  const CardInfo({
    required this.product, // "Wiremit Visa"
    required this.brand, // "Visa"
    required this.last4, // "4417"   ← only the LAST 4 digits!
    required this.expiry, // "08/29"
    required this.holderName, // "TARIRO MOYO"
    required this.status, // active / frozen
    required this.inWallet, // already added to Apple/Google Wallet? true/false
  });

  /// "Wiremit Visa".
  final String product;

  /// "Visa".
  final String brand;

  /// Only the last four digits are ever held outside the secrets service.
  final String last4;
  final String expiry;
  final String holderName;
  final CardStatus status;
  final bool inWallet;

  CardInfo copyWith({bool? inWallet, CardStatus? status}) => CardInfo(
    product: product,
    brand: brand,
    last4: last4,
    expiry: expiry,
    holderName: holderName,
    status: status ?? this.status,
    inWallet: inWallet ?? this.inWallet,
  );

  /// Never print card data: logs only ever see the last four digits.
  @override
  String toString() => 'CardInfo(•••• $last4)';
}

class Dashboard {
  const Dashboard({
    required this.firstName,
    required this.lastName,
    required this.balanceCents,
    required this.currency,
    required this.card,
    required this.identityStatus,
    required this.activities,
  });

  final String firstName;
  final String lastName;
  final int balanceCents;
  final String currency;
  final CardInfo card;
  final IdentityStatus identityStatus;
  final List<Activity> activities;

  String get fullName => '$firstName $lastName';

  Dashboard copyWith({CardInfo? card, IdentityStatus? identityStatus}) =>
      Dashboard(
        firstName: firstName,
        lastName: lastName,
        balanceCents: balanceCents,
        currency: currency,
        card: card ?? this.card,
        identityStatus: identityStatus ?? this.identityStatus,
        activities: activities,
      );
}

/// Full card details, only available after biometric confirmation.
class CardSecrets {
  const CardSecrets({required this.number, required this.cvv});
  final String number;
  final String cvv;

  @override
  String toString() => 'CardSecrets(redacted)';
}

enum DocumentType { passport, nationalId, licence }
