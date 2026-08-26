class Money {
  final int amountMinor; // in smallest currency unit (e.g. paise for INR)
  final String currency; // INR, USD

  const Money({
    required this.amountMinor,
    this.currency = 'INR',
  });

  factory Money.fromRupees(double rupees, {String currency = 'INR'}) {
    return Money(
      amountMinor: (rupees * 100).round(),
      currency: currency,
    );
  }

  double get amountMajor => amountMinor / 100.0;

  String get formatted {
    if (currency == 'INR') {
      return '₹${amountMajor.toStringAsFixed(amountMinor % 100 == 0 ? 0 : 2)}';
    }
    return '$currency ${amountMajor.toStringAsFixed(2)}';
  }

  Money operator +(Money other) {
    assert(currency == other.currency);
    return Money(
        amountMinor: amountMinor + other.amountMinor, currency: currency);
  }

  Money operator -(Money other) {
    assert(currency == other.currency);
    return Money(
        amountMinor: amountMinor - other.amountMinor, currency: currency);
  }
}
