// Offer Status Enum
enum OfferStatus {
  ACTIVE,
  INACTIVE,
  SOLD,
  PENDING,
  CANCELED,
  SOLD_OUT;

  String get value => name;
}

// Offer Condition Enum
enum OfferCondition {
  NEW,
  USED_LIKE_NEW,
  USED_GOOD,
  USED_FAIR;

  String get value => name;

  String get displayName {
    switch (this) {
      case OfferCondition.NEW:
        return 'Novo';
      case OfferCondition.USED_LIKE_NEW:
        return 'Usado - Como Novo';
      case OfferCondition.USED_GOOD:
        return 'Usado - Bom';
      case OfferCondition.USED_FAIR:
        return 'Usado - Regular';
    }
  }
}

enum MessageStatus {
  SENDING,
  SENT,
  DELIVERED,
  READ,
  FAILED;

  String get value => name;
}

enum MessageType {
  TEXT,
  IMAGE,
  OFFER,
  SYSTEM;

  String get value => name;
}

enum SaleStatus {
  PENDING,
  COMPLETED,
  CANCELLED;

  String get value => name;
}

enum Plan {
  FREE,
  PREMIUM,
  ENTERPRISE;

  String get value => name;
}

extension OfferStatusExtension on String {
  OfferStatus toOfferStatus() {
    return OfferStatus.values.firstWhere(
      (e) => e.name == this,
      orElse: () => OfferStatus.ACTIVE,
    );
  }
}

extension OfferConditionExtension on String {
  OfferCondition toOfferCondition() {
    return OfferCondition.values.firstWhere(
      (e) => e.name == this,
      orElse: () => OfferCondition.NEW,
    );
  }
}

extension MessageStatusExtension on String {
  MessageStatus toMessageStatus() {
    return MessageStatus.values.firstWhere(
      (e) => e.name == this,
      orElse: () => MessageStatus.SENT,
    );
  }
}

extension MessageTypeExtension on String {
  MessageType toMessageType() {
    return MessageType.values.firstWhere(
      (e) => e.name == this,
      orElse: () => MessageType.TEXT,
    );
  }
}

extension SaleStatusExtension on String {
  SaleStatus toSaleStatus() {
    return SaleStatus.values.firstWhere(
      (e) => e.name == this,
      orElse: () => SaleStatus.PENDING,
    );
  }
}

extension PlanExtension on String {
  Plan toPlan() {
    return Plan.values.firstWhere(
      (e) => e.name == this,
      orElse: () => Plan.FREE,
    );
  }
}
