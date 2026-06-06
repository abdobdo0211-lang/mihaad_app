import 'dart:convert';

import 'package:crypto/crypto.dart';

class RequestSigner {
  const RequestSigner({required this.secret});

  final String secret;

  String sign({
    required String method,
    required Uri uri,
    required String body,
    required String timestamp,
  }) {
    final payload = '$method|${uri.path}|$timestamp|$body';
    return Hmac(
      sha256,
      utf8.encode(secret),
    ).convert(utf8.encode(payload)).toString();
  }
}
