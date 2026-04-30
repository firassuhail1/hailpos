class Ordertype {}

enum OrderType {
  dineIn('dine_in'),
  takeAway('take_away');

  // Constructor untuk menyimpan nilai string-nya
  const OrderType(this.value);
  final String value;
}
