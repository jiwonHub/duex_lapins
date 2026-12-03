import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool canShareProduct(String title, String url) {
  try {
    return web.window.navigator.canShare(
      web.ShareData(
        title: title,
        url: url,
      ),
    );
  } catch (_) {
    return false;
  }
}

Future<void> shareProduct(
    BuildContext context,
    String title,
    String url,
    ) async {
  await web.window.navigator
      .share(
    web.ShareData(
      title: title,
      url: url,
    ),
  )
      .toDart;
}