import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/home/feed_repository.dart';

void main() {
  test('second tap is ignored until the first request ends', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final overrides = container.read(likeOverridesProvider.notifier);

    expect(overrides.tryBegin('w1'), isTrue);
    expect(overrides.tryBegin('w1'), isFalse);
    // Jiny workout neni blokovany.
    expect(overrides.tryBegin('w2'), isTrue);

    overrides.end('w1');
    expect(overrides.tryBegin('w1'), isTrue);
  });

  test('set and rollback change the shown like state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final overrides = container.read(likeOverridesProvider.notifier);

    overrides.set('w1', true);
    expect(container.read(likeOverridesProvider)['w1'], isTrue);

    overrides.rollback('w1', false);
    expect(container.read(likeOverridesProvider)['w1'], isFalse);
  });
}
