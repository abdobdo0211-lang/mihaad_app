import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../core/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../core/security/request_signer.dart';
import '../../core/security/session_store.dart';

typedef UnauthorizedCallback = Future<void> Function();

class ProductionApiClient {
  ProductionApiClient({
    http.Client? client,
    SessionStore? sessionStore,
    RequestSigner? signer,
    UnauthorizedCallback? onUnauthorized,
  }) : _client = client ?? http.Client(),
       _sessionStore = sessionStore ?? SessionStore(),
       _signer = signer,
       _onUnauthorized = onUnauthorized;

  final http.Client _client;
  final SessionStore _sessionStore;
  final RequestSigner? _signer;
  final UnauthorizedCallback? _onUnauthorized;

  Future<Map<String, dynamic>> sendJson(
    String method,
    String path, {
    Map<String, dynamic>? params,
    Map<String, dynamic>? body,
    bool auth = true,
    int retryCount = 2,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path').replace(
      queryParameters: params?.map((key, value) => MapEntry(key, '$value')),
    );
    final bodyText = jsonEncode(body ?? {});
    final requestId = const Uuid().v4();
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final session = await _sessionStore.read();
    final signer = _signer;

    if (auth && session?.isExpired == true) {
      await _onUnauthorized?.call();
      throw const AuthException('انتهت صلاحية الجلسة، برجاء تسجيل الدخول');
    }
    final accessToken = session?.accessToken;

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Request-Id': requestId,
      'X-Request-Timestamp': timestamp,
      if (auth && accessToken != null) 'Authorization': 'Bearer $accessToken',
      if (signer != null)
        'X-Signature': signer.sign(
          method: method,
          uri: uri,
          body: bodyText,
          timestamp: timestamp,
        ),
    };

    for (var attempt = 0; attempt <= retryCount; attempt++) {
      final stopwatch = Stopwatch()..start();
      try {
        AppLogger.info('HTTP $method $uri', {'requestId': requestId});
        final response = await _send(
          method,
          uri,
          headers,
          bodyText,
        ).timeout(const Duration(seconds: 25));
        stopwatch.stop();
        AppLogger.info('HTTP ${response.statusCode} $method $path', {
          'requestId': requestId,
          'durationMs': stopwatch.elapsedMilliseconds,
        });

        if (response.statusCode == HttpStatus.unauthorized) {
          await _onUnauthorized?.call();
          throw const AuthException('انتهت صلاحية الجلسة');
        }

        final decoded = response.body.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(response.body);
        final json = decoded is Map<String, dynamic>
            ? decoded
            : {'data': decoded};

        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw ApiException(
            json['message']?.toString() ?? 'حدث خطأ أثناء الاتصال',
            code: '${response.statusCode}',
            details: json,
          );
        }
        return json;
      } on AuthException {
        rethrow;
      } on ApiException {
        rethrow;
      } on TimeoutException catch (error) {
        if (attempt == retryCount) {
          throw NetworkException('انتهت مهلة الاتصال', details: error);
        }
        await _backoff(attempt);
      } on SocketException catch (error) {
        if (attempt == retryCount) {
          throw NetworkException('تعذر الاتصال بالشبكة', details: error);
        }
        await _backoff(attempt);
      } catch (error, stackTrace) {
        AppLogger.error('HTTP request failed', error, stackTrace);
        if (attempt == retryCount) {
          throw ApiException('تعذر الاتصال بالباك اند', details: error);
        }
        await _backoff(attempt);
      }
    }

    throw const NetworkException('تعذر تنفيذ الطلب');
  }

  Future<Map<String, dynamic>> sendMultipart(
    String method,
    String path, {
    Map<String, String> fields = const {},
    String? filePath,
    String fileField = 'photo',
    bool auth = true,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final session = await _sessionStore.read();
    if (auth && session?.isExpired == true) {
      await _onUnauthorized?.call();
      throw const AuthException('انتهت صلاحية الجلسة');
    }

    final request = http.MultipartRequest(method.toUpperCase(), uri)
      ..headers['Accept'] = 'application/json'
      ..fields.addAll(fields);
    final accessToken = session?.accessToken;
    if (auth && accessToken != null) {
      request.headers['Authorization'] = 'Bearer $accessToken';
    }
    if (filePath != null && filePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
    }

    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 40));
      final response = await http.Response.fromStream(streamed);
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      final json = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};

      if (response.statusCode == HttpStatus.unauthorized) {
        await _onUnauthorized?.call();
        throw const AuthException('انتهت صلاحية الجلسة');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          json['message']?.toString() ?? 'تعذر رفع الصورة',
          code: '${response.statusCode}',
          details: json,
        );
      }
      return json;
    } on AuthException {
      rethrow;
    } on ApiException {
      rethrow;
    } on TimeoutException catch (error) {
      throw NetworkException('انتهت مهلة رفع الصورة', details: error);
    } on SocketException catch (error) {
      throw NetworkException('تعذر الاتصال بالشبكة', details: error);
    }
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    String body,
  ) {
    switch (method.toUpperCase()) {
      case 'GET':
        return _client.get(uri, headers: headers);
      case 'POST':
        return _client.post(uri, headers: headers, body: body);
      case 'PUT':
        return _client.put(uri, headers: headers, body: body);
      case 'DELETE':
        return _client.delete(uri, headers: headers);
      default:
        throw const ApiException('طريقة اتصال غير مدعومة');
    }
  }

  Future<void> _backoff(int attempt) {
    return Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
  }
}
