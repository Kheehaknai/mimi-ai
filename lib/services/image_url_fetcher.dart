import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

/// Image downloaded from a link in the user's message.
class LinkedImage {
  LinkedImage({required this.base64, required this.name});
  final String base64;
  final String name;
}

const int maxLinkedImageBytes = 4 * 1024 * 1024;

final RegExp _imageUrlPattern = RegExp(
  r'https?://[^\s<>"]+?\.(?:jpe?g|png|webp)(?:[?#][^\s<>")\]]*)?(?=$|[\s<>")\]，。])',
  caseSensitive: false,
);

/// First http/https link in [text] that ends with .jpg/.jpeg/.png/.webp.
String? extractImageUrl(String text) =>
    _imageUrlPattern.firstMatch(text)?.group(0);

/// Downloads [url] (≤4 MB, 10 s timeout, image/* only) and returns it as base64.
/// Returns null on any failure.
Future<LinkedImage?> fetchLinkedImage(String url, {Dio? dio}) async {
  final client = dio ?? Dio();
  final cancel = CancelToken();
  try {
    final resp = await client
        .get<ResponseBody>(
          url,
          cancelToken: cancel,
          options: Options(
            responseType: ResponseType.stream,
            sendTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        )
        .timeout(const Duration(seconds: 10));
    final type = (resp.headers.value(Headers.contentTypeHeader) ?? '')
        .toLowerCase();
    if (resp.statusCode != 200 || !type.startsWith('image/')) {
      cancel.cancel();
      return null;
    }
    final declared = int.tryParse(resp.headers.value('content-length') ?? '');
    if (declared != null && declared > maxLinkedImageBytes) {
      cancel.cancel();
      return null;
    }
    final bytes = <int>[];
    await for (final chunk in resp.data!.stream.timeout(
      const Duration(seconds: 10),
    )) {
      bytes.addAll(chunk);
      if (bytes.length > maxLinkedImageBytes) {
        cancel.cancel();
        return null;
      }
    }
    if (bytes.isEmpty) return null;
    final ext = type.contains('png')
        ? 'png'
        : type.contains('webp')
            ? 'webp'
            : 'jpg';
    return LinkedImage(base64: base64Encode(bytes), name: 'linked.$ext');
  } catch (_) {
    return null;
  }
}
