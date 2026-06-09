class ClientsTourContent {
  const ClientsTourContent({required this.steps});

  final Map<String, ClientsTourStepContent> steps;

  ClientsTourStepContent? operator [](String key) => steps[key];

  factory ClientsTourContent.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['tour'] is Map<String, dynamic>
        ? (json['tour'] as Map<String, dynamic>)['steps']
        : null;

    final steps = <String, ClientsTourStepContent>{};
    if (rawSteps is Map<String, dynamic>) {
      for (final entry in rawSteps.entries) {
        if (entry.value is Map<String, dynamic>) {
          steps[entry.key] = ClientsTourStepContent.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
    }

    return ClientsTourContent(steps: steps);
  }
}

class ClientsTourStepContent {
  const ClientsTourStepContent({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  factory ClientsTourStepContent.fromJson(Map<String, dynamic> json) {
    return ClientsTourStepContent(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class ClientsTourException implements Exception {
  const ClientsTourException(this.message);

  final String message;

  @override
  String toString() => message;
}
