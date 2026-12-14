import '../domain/models.dart';

/// Mirrors the JSON exactly (snake_case keys). Converts itself into the
/// domain model so nothing outside the data layer sees raw JSON.
class DashboardDto {
  const DashboardDto({
    required this.firstName,
    required this.lastName,
    required this.balanceCents,
    required this.currency,
    required this.cardBrand,
    required this.cardProduct,
    required this.cardLast4,
    required this.cardExpiry,
    required this.cardStatus,
  });

  final String firstName;
  final String lastName;
  final int balanceCents;
  final String currency;
  final String cardBrand;
  final String cardProduct;
  final String cardLast4;
  final String cardExpiry;
  final String cardStatus;

  /// Throws a [FormatException] if the JSON does not have the expected shape.
  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    try {
      final customer = json['customer'] as Map<String, dynamic>;
      final balance = json['balance'] as Map<String, dynamic>;
      final card = json['card'] as Map<String, dynamic>;
      return DashboardDto(
        firstName: customer['first_name'] as String,
        lastName: customer['last_name'] as String,
        balanceCents: balance['amount_cents'] as int,
        currency: balance['currency'] as String,
        cardBrand: card['brand'] as String,
        cardProduct: card['product'] as String,
        cardLast4: card['last4'] as String,
        cardExpiry: card['expiry'] as String,
        cardStatus: card['status'] as String,
      );
    } on TypeError catch (e) {
      throw FormatException('Unexpected dashboard JSON: $e');
    }
  }

  Dashboard toDomain({
    required bool cardInWallet,
    required CardStatus? cardStatusOverride,
    required IdentityStatus identityStatus,
    required List<Activity> activities,
  }) {
    return Dashboard(
      firstName: firstName,
      lastName: lastName,
      balanceCents: balanceCents,
      currency: currency,
      card: CardInfo(
        product: cardProduct,
        brand: cardBrand,
        last4: cardLast4,
        expiry: cardExpiry,
        holderName: '$firstName $lastName'.toUpperCase(),
        status: cardStatusOverride ?? (cardStatus == 'frozen' ? CardStatus.frozen : CardStatus.active),
        inWallet: cardInWallet,
      ),
      identityStatus: identityStatus,
      activities: activities,
    );
  }
}
