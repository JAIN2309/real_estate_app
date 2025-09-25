import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../themes/app_theme.dart';

class CustomImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CustomImageWidget({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    // Check if the image is a base64 data URL
    if (imageUrl.startsWith('data:image/')) {
      return _buildBase64Image();
    } else if (imageUrl.startsWith('http')) {
      // Network image
      return _buildNetworkImage();
    } else {
      // Fallback to error widget
      return _buildErrorWidget();
    }
  }

  Widget _buildBase64Image() {
    try {
      // Extract base64 data from data URL
      final base64String = imageUrl.split(',')[1];
      final Uint8List bytes = base64Decode(base64String);

      Widget imageWidget = Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );

      if (borderRadius != null) {
        imageWidget = ClipRRect(
          borderRadius: borderRadius!,
          child: imageWidget,
        );
      }

      return imageWidget;
    } catch (e) {
      return _buildErrorWidget();
    }
  }

  Widget _buildNetworkImage() {
    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => placeholder ?? _buildPlaceholder(),
      errorWidget: (context, url, error) => errorWidget ?? _buildErrorWidget(),
    );

    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: AppTheme.gray100,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: AppTheme.gray100,
      child: const Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 48,
          color: AppTheme.gray400,
        ),
      ),
    );
  }
}
