String returnQuantityText(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}
