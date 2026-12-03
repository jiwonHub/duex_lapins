import 'package:deux_lapins/app/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentlyViewedViewModel
    extends AsyncNotifier<List<String>> {
  static const int maxItems = 30;

  Future<void> _pending = Future<void>.value();

  @override
  Future<List<String>> build() {
    return ref.watch(recentlyViewedRepositoryProvider).load();
  }

  Future<void> record(String productId) {
    if (productId.isEmpty) return Future<void>.value();

    return _mutate((ids) {
      return <String>[
        productId,
        ...ids.where((id) => id != productId),
      ].take(maxItems).toList(growable: false);
    });
  }

  Future<void> remove(String productId) {
    return _mutate((ids) {
      return ids
          .where((id) => id != productId)
          .toList(growable: false);
    });
  }

  Future<void> clear() {
    return _mutate((_) => const <String>[]);
  }

  Future<void> _mutate(
      List<String> Function(List<String>) transform,
      ) {
    final operation = _pending.then<void>((_) async {
      try {
        await future;
      } catch (_) {
        // 최초 조회 실패 시에도 저장소 접근을 다시 시도한다.
      }

      final repository = ref.read(
        recentlyViewedRepositoryProvider,
      );

      final currentIds = await repository.load();

      final nextIds = List<String>.unmodifiable(
        transform(currentIds),
      );

      await repository.save(nextIds);

      state = AsyncData(nextIds);
    });

    _pending = operation.then<void>(
          (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }
}

final recentlyViewedViewModelProvider =
AsyncNotifierProvider<RecentlyViewedViewModel, List<String>>(
  RecentlyViewedViewModel.new,
);