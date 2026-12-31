part of '../../yarsoft_scales.dart';

/// One decoded frame. Weight is in kilograms. Null stability means unknown.
/// Price and total are raw minor units. A false flag may also mean unavailable.
class Reading {
  final double kg;
  final bool? stable;
  final bool tare, zero;
  final int? price, total;
  const Reading(
    this.kg,
    this.stable, {
    this.tare = false,
    this.zero = false,
    this.price,
    this.total,
  });
}
