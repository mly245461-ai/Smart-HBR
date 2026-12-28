class Reading {
  final DateTime time;
  final double left;
  final double right;

  const Reading({
    required this.time,
    required this.left,
    required this.right,
  });

  double get difference => (left - right).abs();

  double get average => (left + right) / 2;

  factory Reading.fromJson(Map<String, dynamic> json) {
    double number(dynamic value) =>
        double.tryParse('$value') ?? 0;

    return Reading(
      time: DateTime.now(),
      left: number(json['left'] ?? json['north'] ?? json['t1']),
      right: number(json['right'] ?? json['south'] ?? json['t2']),
    );
  }
}
