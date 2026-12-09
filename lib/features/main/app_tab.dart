import 'package:flutter/material.dart';

typedef OpenItemDetail = void Function(int itemId);

class AppTab {
  final NavigationDestination destination;

  final Widget Function(OpenItemDetail openDetail) buildPage;

  final VoidCallback? onReturnFromDetail;

  final VoidCallback dispose;

  const AppTab({
    required this.destination,
    required this.buildPage,
    required this.dispose,
    this.onReturnFromDetail,
  });
}