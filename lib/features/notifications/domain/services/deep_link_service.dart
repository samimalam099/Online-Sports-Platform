import 'package:flutter/material.dart';

class DeepLinkDestination {
  final String routePath;
  final Map<String, dynamic> queryParameters;

  const DeepLinkDestination({
    required this.routePath,
    this.queryParameters = const {},
  });
}

abstract class DeepLinkService {
  DeepLinkDestination? parse(String deepLinkUri);
  void navigate(BuildContext context, String deepLinkUri);
}
