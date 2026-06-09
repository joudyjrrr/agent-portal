class GeneralInviteContent {
  const GeneralInviteContent({
    required this.message,
    required this.yes,
    required this.no,
    required this.declineGuide,
  });

  final String message;
  final String yes;
  final String no;
  final GeneralInviteDeclineGuide declineGuide;

  factory GeneralInviteContent.fromJson(Map<String, dynamic> json) {
    final decline = json['declineGuide'];
    return GeneralInviteContent(
      message: json['message'] as String? ?? '',
      yes: json['yes'] as String? ?? '',
      no: json['no'] as String? ?? '',
      declineGuide: decline is Map<String, dynamic>
          ? GeneralInviteDeclineGuide.fromJson(decline)
          : const GeneralInviteDeclineGuide(
              message: '',
              finish: '',
              pageTourMessage: '',
            ),
    );
  }
}

class GeneralInviteDeclineGuide {
  const GeneralInviteDeclineGuide({
    required this.message,
    required this.finish,
    required this.pageTourMessage,
  });

  final String message;
  final String finish;
  final String pageTourMessage;

  factory GeneralInviteDeclineGuide.fromJson(Map<String, dynamic> json) {
    return GeneralInviteDeclineGuide(
      message: json['message'] as String? ?? '',
      finish: json['finish'] as String? ?? '',
      pageTourMessage: json['pageTourMessage'] as String? ?? '',
    );
  }
}

class GeneralInviteException implements Exception {
  const GeneralInviteException(this.message);

  final String message;

  @override
  String toString() => message;
}
