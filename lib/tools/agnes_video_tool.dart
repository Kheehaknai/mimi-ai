import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/media_item.dart';
import '../core/service_locator.dart';
import '../services/media_storage.dart';
import '../tools/base_tool.dart';
import 'agnes_video_tool.g.dart';

class AgnesVideoTool extends AgentTool {
  final String? apiKey;

  AgnesVideoTool({this.apiKey});

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 10),
    ),
  );

  @override
  String get name => 'generate_video';

  @override
  String get description => agnesVideoToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'prompt': {
        'type': 'string',
        'description': 'Video content description, including subject, action, scene, camera movement, lighting and visual style',
      },
      'image_url': {
        'type': 'string',
        'description':
            'URL or base64 encoding (data:image/png;base64,... format) of an input image, for image-to-video. Leave empty for text-to-video',
      },
      'duration': {
        'type': 'string',
        'description': 'Video length: short (about 3 s), medium (about 5 s), long (about 10 s). Default medium',
      },
    },
    'required': ['prompt'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    if (apiKey == null || apiKey!.isEmpty) {
      return 'Video generation needs an API key';
    }

    final prompt = args['prompt'] as String?;
    if (prompt == null || prompt.isEmpty) {
      return 'Error: please provide a video description (prompt)';
    }

    final imageUrl = args['image_url'] as String?;
    final duration = args['duration'] as String? ?? 'medium';

    // Map duration to frames
    final (numFrames, _) = switch (duration) {
      'short' => (81, 24),
      'long' => (241, 24),
      _ => (121, 24),
    };

    try {
      // Step 1: Create video task
      final body = <String, dynamic>{
        'model': 'agnes-video-v2.0',
        'prompt': prompt,
        'num_frames': numFrames,
        'frame_rate': 24,
      };

      if (imageUrl != null && imageUrl.isNotEmpty) {
        body['image'] = imageUrl;
      }

      final createResp = await _dio.post(
        'https://apihub.agnes-ai.com/v1/videos',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: body,
      );

      final videoId = createResp.data['video_id'] as String?;
      if (videoId == null || videoId.isEmpty) {
        return 'Video task creation failed: no video_id received';
      }

      // Step 2: Poll for completion
      const maxAttempts = 120; // 10 minutes at 5s intervals
      for (var i = 0; i < maxAttempts; i++) {
        await Future.delayed(const Duration(seconds: 5));

        final queryResp = await _dio.get(
          'https://apihub.agnes-ai.com/agnesapi',
          queryParameters: {'video_id': videoId},
          options: Options(headers: {'Authorization': 'Bearer $apiKey'}),
        );

        final status = queryResp.data['status'] as String?;

        if (status == 'completed') {
          // Try multiple possible URL fields from the API response
          final videoUrl =
              (queryResp.data['url'] as String?) ??
              (queryResp.data['video_url'] as String?) ??
              (queryResp.data['output_url'] as String?) ??
              (queryResp.data['download_url'] as String?) ??
              (queryResp.data['remixed_from_video_id'] as String?);
          if (videoUrl == null || videoUrl.isEmpty) {
            return 'Video generation finished but no download URL was returned: ${queryResp.data.keys.join(', ')}';
          }

          // Download video to temp (for playback) and docs (for storage)
          final tempDir = await getTemporaryDirectory();
          final docsDir = await getApplicationDocumentsDirectory();
          final fileName =
              'agnes_video_${DateTime.now().millisecondsSinceEpoch}.mp4';
          final tempFile = File('${tempDir.path}/$fileName');
          await _dio.download(videoUrl, tempFile.path);
          // Copy to permanent storage
          final docsFile = await tempFile.copy('${docsDir.path}/$fileName');
          await tempFile.delete(); // 清理临时文件
          await getIt<MediaStorage>().add(
            MediaItem(
              id: const Uuid().v4(),
              type: MediaType.video,
              filePath: docsFile.path,
              prompt: prompt,
            ),
          );

          final type = imageUrl != null ? 'image-to-video' : 'text-to-video';
          return '[$type] Video generated\n\n![Generated video](file://${docsFile.path})';
        }

        if (status == 'failed') {
          final error = queryResp.data['error'];
          return 'Video generation failed: $error';
        }

        // Still processing — continue polling
        if (i % 4 == 3) {
          // Yield progress info every ~20s (the tool can't yield mid-execution, but this keeps the process alive)
        }
      }

      return 'Video generation timed out (waited more than 10 minutes)';
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401) return 'Invalid API key, please check the configuration';
      if (code == 400) return 'Bad request parameters: ${e.response?.data}';
      return 'Video generation request failed (${code ?? e.type.name})';
    } catch (e) {
      return 'Video generation error: $e';
    }
  }
}
