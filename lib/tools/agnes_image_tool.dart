import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/media_item.dart';
import '../core/service_locator.dart';
import '../services/media_storage.dart';
import '../tools/base_tool.dart';
import 'agnes_image_tool.g.dart';

class AgnesImageTool extends AgentTool {
  /// API Key for Agnes AI (set via settings)
  final String? apiKey;

  AgnesImageTool({this.apiKey});

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
    ),
  );

  @override
  String get name => 'generate_image';

  @override
  String get description => agnesImageToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'prompt': {
        'type': 'string',
        'description':
            'Image generation prompt. Describe the subject, scene, style, lighting, composition and quality requirements. E.g. "A futuristic city at sunset, neon lights, cinematic realism, wide-angle"',
      },
      'size': {
        'type': 'string',
        'description':
            'Output image size as width x height. Common values: 1024x768, 768x1024, 1024x1024. Default 1024x768',
      },
      'image_url': {
        'type': 'string',
        'description':
            'Public URL or base64-encoded data (data:image/png;base64,... format) of an input image, for image-to-image. Leave empty for text-to-image',
      },
    },
    'required': ['prompt'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (apiKey == null || apiKey!.isEmpty) {
      return 'Image generation needs an API key. Provide the Agnes AI API key in Settings.';
    }

    final prompt = args['prompt'] as String?;
    if (prompt == null || prompt.isEmpty) {
      return 'Error: please provide an image description (prompt)';
    }

    final size = args['size'] as String? ?? '1024x768';
    final imageUrl = args['image_url'] as String?;

    try {
      final body = <String, dynamic>{
        'model': 'agnes-image-2.1-flash',
        'prompt': prompt,
        'size': size,
      };

      // Request base64 for reliable delivery (no extra network request by client)
      if (imageUrl != null && imageUrl.isNotEmpty) {
        final isBase64 = imageUrl.startsWith('data:image');
        if (isBase64) {
          body['extra_body'] = {
            'image': [imageUrl],
            'response_format': 'b64_json',
          };
        } else {
          body['extra_body'] = {
            'image': [imageUrl],
            'response_format': 'b64_json',
          };
        }
      } else {
        body['return_base64'] = true;
      }

      final response = await _dio.post(
        'https://apihub.agnes-ai.com/v1/images/generations',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: body,
      );

      final data = response.data;
      final imageData = (data['data'] as List?)?.firstOrNull;
      if (imageData == null) {
        return 'Image generation failed: no image data received';
      }

      // Try URL first, fallback to base64
      final imageResultUrl = imageData['url'] as String?;
      final b64 = imageData['b64_json'] as String?;

      // Save base64 to permanent file
      if (b64 != null && b64.isNotEmpty) {
        final bytes = base64Decode(b64);
        final dir = await getApplicationDocumentsDirectory();
        final file = File(
          '${dir.path}/agnes_img_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await file.writeAsBytes(bytes);
        final type = imageUrl != null ? 'image-to-image' : 'text-to-image';
        await getIt<MediaStorage>().add(
          MediaItem(
            id: const Uuid().v4(),
            type: MediaType.image,
            filePath: file.path,
            prompt: prompt,
          ),
        );
        return '[$type] Image generated\n\n![Generated image](file://${file.path})';
      }

      // Fallback to URL
      if (imageResultUrl != null && imageResultUrl.isNotEmpty) {
        // 下载图片到本地并保存到 MediaStorage
        final tempDir = await getTemporaryDirectory();
        final docsDir = await getApplicationDocumentsDirectory();
        final fileName = 'agnes_img_${DateTime.now().millisecondsSinceEpoch}.png';
        final tempFile = File('${tempDir.path}/$fileName');
        await _dio.download(imageResultUrl, tempFile.path);
        final docsFile = await tempFile.copy('${docsDir.path}/$fileName');
        await tempFile.delete(); // 清理临时文件
        await getIt<MediaStorage>().add(
          MediaItem(
            id: const Uuid().v4(),
            type: MediaType.image,
            filePath: docsFile.path,
            prompt: prompt,
          ),
        );
        final type = imageUrl != null ? 'image-to-image' : 'text-to-image';
        return '[$type] Image generated\n\n![Generated image](file://${docsFile.path})';
      }

      return 'Image generation failed: the API returned no image data';
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401) return 'Invalid API key, please check the configuration';
      if (code == 400) return 'Bad request parameters: ${e.response?.data}';
      if (code == 429) return 'Too many requests, please try again later';
      return 'Image generation request failed (${code ?? e.type.name})';
    } catch (e) {
      return 'Image generation error: $e';
    }
  }
}
