import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/image_url_fetcher.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.build);
  final ResponseBody Function() build;
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s,
          Future<void>? c) async =>
      build();
  @override
  void close({bool force = false}) {}
}

Dio _dio(ResponseBody Function() b) => Dio()..httpClientAdapter = _Adapter(b);

ResponseBody _body(List<int> bytes, String type, {int status = 200}) =>
    ResponseBody.fromBytes(bytes, status, headers: {
      Headers.contentTypeHeader: [type],
    });

void main() {
  test('extractImageUrl finds jpg/jpeg/png/webp links only', () {
    expect(extractImageUrl('ดูรูป https://a.com/x/cat.JPG ด้วย'),
        'https://a.com/x/cat.JPG');
    expect(extractImageUrl('http://a.com/p.png?v=1 hi'), 'http://a.com/p.png?v=1');
    expect(extractImageUrl('see (https://a.com/p.webp)'), 'https://a.com/p.webp');
    expect(extractImageUrl('https://a.com/doc.pdf'), isNull);
    expect(extractImageUrl('https://a.com/page'), isNull);
    expect(extractImageUrl('no link .png'), isNull);
  });

  test('downloads image and encodes base64', () async {
    final img = await fetchLinkedImage('https://a.com/a.png',
        dio: _dio(() => _body([1, 2, 3, 4], 'image/png')));
    expect(img, isNotNull);
    expect(img!.base64, base64Encode([1, 2, 3, 4]));
    expect(img.name, 'linked.png');
  });

  test('rejects non-image content type', () async {
    expect(
        await fetchLinkedImage('https://a.com/a.png',
            dio: _dio(() => _body([1, 2], 'text/html'))),
        isNull);
  });

  test('rejects image over 4 MB', () async {
    final big = List<int>.filled(maxLinkedImageBytes + 1, 7);
    expect(
        await fetchLinkedImage('https://a.com/a.jpg',
            dio: _dio(() => _body(big, 'image/jpeg'))),
        isNull);
  });

  test('returns null on HTTP error and on exception', () async {
    expect(
        await fetchLinkedImage('https://a.com/a.jpg',
            dio: _dio(() => _body([1], 'image/jpeg', status: 404))),
        isNull);
    expect(
        await fetchLinkedImage('https://a.com/a.jpg',
            dio: _dio(() => throw Exception('offline'))),
        isNull);
  });
}
