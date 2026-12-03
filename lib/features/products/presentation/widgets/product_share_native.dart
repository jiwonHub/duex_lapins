import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

bool canShareProduct(String title, String url) {
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}

Future<void> shareProduct(
    BuildContext context,
    String title,
    String url,
    ) async {
  final box = context.findRenderObject();

  final origin = box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : const Rect.fromLTWH(1, 1, 1, 1);

  await SharePlus.instance.share(
    ShareParams(
      title: title,
      text: '$title\n$url',
      sharePositionOrigin: origin,
    ),
  );
}