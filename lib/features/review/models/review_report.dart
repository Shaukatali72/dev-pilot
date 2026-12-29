class Finding {
  const Finding({
    required this.rule,
    required this.severity,
    required this.line,
    required this.title,
    required this.recommendation,
  });

  factory Finding.fromJson(Map<String, Object?> json) {
    final rule = json['rule'];
    final severity = json['severity'];
    final line = json['line'];
    final title = json['title'];
    final recommendation = json['recommendation'];
    if (rule is! String ||
        severity is! String ||
        line is! int ||
        title is! String ||
        recommendation is! String) {
      throw const FormatException('Invalid finding');
    }
    return Finding(
      rule: rule,
      severity: severity,
      line: line,
      title: title,
      recommendation: recommendation,
    );
  }

  final String rule;
  final String severity;
  final int line;
  final String title;
  final String recommendation;
}

class ReviewReport {
  const ReviewReport({
    required this.lines,
    required this.findings,
    this.mode = 'heuristic',
  });

  factory ReviewReport.fromJson(Map<String, Object?> json) {
    final findings = json['findings'];
    final lines = json['lines'];
    if (findings is! List<Object?> ||
        lines is! int ||
        (json['mode'] != 'heuristic' && json['mode'] != 'live')) {
      throw const FormatException('Invalid review response');
    }
    final parsed = <Finding>[];
    for (final item in findings) {
      if (item is! Map<String, Object?>) {
        throw const FormatException('Invalid finding');
      }
      parsed.add(Finding.fromJson(item));
    }
    return ReviewReport(
      lines: lines,
      findings: List.unmodifiable(parsed),
      mode: json['mode']! as String,
    );
  }

  final String mode;
  final int lines;
  final List<Finding> findings;
}
