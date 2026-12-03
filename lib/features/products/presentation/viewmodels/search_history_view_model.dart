import 'package:deux_lapins/app/di/providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchHistoryViewModel
    extends AsyncNotifier<List<String>> {
  static const int maxItems = 10;

  Future<void> _pending = Future<void>.value();

  @override
  Future<List<String>> build() {
    return ref.watch(searchHistoryRepositoryProvider).load();
  }

  Future<void> record(String keyword) async {
    final normalized = keyword.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    if (normalized.isEmpty) return;

    try {
      await _mutate((keywords) {
        return <String>[
          normalized,
          ...keywords.where(
                (item) =>
            item.toLowerCase() != normalized.toLowerCase(),
          ),
        ].take(maxItems).toList(growable: false);
      });
    } catch (_) {
      debugPrint('[SEARCH] 검색 기록 저장 실패');
    }
  }

  Future<void> remove(String keyword) {
    return _mutate(
          (keywords) => keywords
          .where(
            (item) =>
        item.toLowerCase() != keyword.toLowerCase(),
      )
          .toList(growable: false),
    );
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
        // 최초 조회 실패 시 저장소 접근을 다시 시도한다.
      }

      final repository = ref.read(
        searchHistoryRepositoryProvider,
      );

      final current = await repository.load();

      final next = List<String>.unmodifiable(
        transform(current),
      );

      await repository.save(next);

      state = AsyncData(next);
    });

    _pending = operation.then<void>(
          (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }
}

final searchHistoryViewModelProvider =
AsyncNotifierProvider<SearchHistoryViewModel, List<String>>(
  SearchHistoryViewModel.new,
);