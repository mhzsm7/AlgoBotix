/// Stock history model for tracking stock changes
class StockHistory {
  final int? id;
  final String productId;
  final int previousStock;
  final int newStock;
  final int changeAmount;
  final DateTime timestamp;

  StockHistory({
    this.id,
    required this.productId,
    required this.previousStock,
    required this.newStock,
    required this.changeAmount,
    required this.timestamp,
  });

  /// Convert StockHistory to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'previousStock': previousStock,
      'newStock': newStock,
      'changeAmount': changeAmount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create StockHistory from database Map
  factory StockHistory.fromMap(Map<String, dynamic> map) {
    return StockHistory(
      id: map['id'] as int?,
      productId: map['productId'] as String,
      previousStock: map['previousStock'] as int,
      newStock: map['newStock'] as int,
      changeAmount: map['changeAmount'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
