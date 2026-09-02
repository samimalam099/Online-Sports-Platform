class NotificationTemplate {
  final String eventType;
  final String language; // e.g. en, hi
  final String titleTemplate;
  final String bodyTemplate;
  final int version;

  const NotificationTemplate({
    required this.eventType,
    this.language = 'en',
    required this.titleTemplate,
    required this.bodyTemplate,
    this.version = 1,
  });

  String formatTitle(Map<String, dynamic> vars) {
    var result = titleTemplate;
    vars.forEach((key, value) {
      result = result.replaceAll('{$key}', value.toString());
    });
    return result;
  }

  String formatBody(Map<String, dynamic> vars) {
    var result = bodyTemplate;
    vars.forEach((key, value) {
      result = result.replaceAll('{$key}', value.toString());
    });
    return result;
  }
}
