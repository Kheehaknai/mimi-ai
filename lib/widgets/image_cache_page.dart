import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import 'common_widgets.dart';
import 'app_toast.dart';
import '../core/service_locator.dart';
import '../services/media_storage.dart';

/// 图片缓存管理页面
class ImageCachePage extends StatefulWidget {
  const ImageCachePage({super.key});

  @override
  State<ImageCachePage> createState() => _ImageCachePageState();
}

class _ImageCachePageState extends State<ImageCachePage> {
  int _cacheSize = 0;
  int _imageCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    setState(() => _loading = true);
    
    // 获取媒体存储信息
    final storage = getIt<MediaStorage>();
    final items = await storage.loadAll();
    
    // 计算缓存大小（这里简化为统计图片数量）
    _imageCount = items.where((item) => item.type.name == 'image').length;
    
    // 估算缓存大小（每张图片约 500KB）
    _cacheSize = _imageCount * 500 * 1024;
    
    setState(() => _loading = false);
  }

  Future<void> _clearCache() async {
    final nc = AgentColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: nc.surface,
        title: Text(currentL10n().imageCacheClear, style: TextStyle(color: nc.textPrimary)),
        content: Text(
          currentL10n().imageCacheClearConfirm(_imageCount),
          style: TextStyle(color: nc.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(currentL10n().commonCancel, style: TextStyle(color: nc.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(currentL10n().tokenClear, style: TextStyle(color: nc.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final storage = getIt<MediaStorage>();
      final items = await storage.loadAll();
      final imageItems = items.where((item) => item.type.name == 'image').toList();
      for (final item in imageItems) {
        await storage.remove(item.id); // 删除文件并更新媒体索引
      }
      // 清 Flutter 内存图片缓存，确保缩略图下次重新解码
      PaintingBinding.instance.imageCache.clear();
      await _loadCacheInfo();
      if (mounted) {
        AppToast.show(context, currentL10n().imageCacheCleared, type: ToastType.success);
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    return Scaffold(
      backgroundColor: nc.background,
      appBar: AppTopBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: nc.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
          tooltip: currentL10n().commonBack,
        ),
        title: currentL10n().imageCacheTitle,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 缓存信息卡片
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: nc.surface,
                    borderRadius: BorderRadius.circular(RadiusToken.md),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.image,
                        size: 48,
                        color: nc.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _formatSize(_cacheSize),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: nc.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentL10n().imageCacheCount(_imageCount),
                        style: TextStyle(
                          fontSize: 15,
                          color: nc.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // 清除缓存按钮
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _clearCache,
                    icon: Icon(Icons.delete, size: 18),
                    label: Text(currentL10n().imageCacheClear),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: nc.error,
                      side: BorderSide(color: nc.error.withValues(alpha: 0.3)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(RadiusToken.r10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // 说明
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: nc.primarySurface,
                    borderRadius: BorderRadius.circular(RadiusToken.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentL10n().imageCacheAbout,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: nc.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentL10n().imageCacheAboutBody,
                        style: TextStyle(
                          fontSize: 13,
                          color: nc.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
