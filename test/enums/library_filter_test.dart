import 'package:flutter_test/flutter_test.dart';
import 'package:microquest/models/enums/library_filter.dart';

void main() {
  group('LibraryFilter Enum Tests', () {
    test('toJson returns correct string values', () {
      expect(LibraryFilter.mine.toJson(), 'mine');
      expect(LibraryFilter.saved.toJson(), 'saved');
      expect(LibraryFilter.discover.toJson(), 'discover');
    });

    test('fromJson returns correct enum values', () {
      expect(LibraryFilterExtension.fromJson('mine'), LibraryFilter.mine);
      expect(LibraryFilterExtension.fromJson('saved'), LibraryFilter.saved);
      expect(
        LibraryFilterExtension.fromJson('discover'),
        LibraryFilter.discover,
      );
    });

    test('fromJson is case insensitive', () {
      expect(LibraryFilterExtension.fromJson('MINE'), LibraryFilter.mine);
      expect(LibraryFilterExtension.fromJson('Saved'), LibraryFilter.saved);
      expect(
        LibraryFilterExtension.fromJson('DISCOVER'),
        LibraryFilter.discover,
      );
    });

    test('fromJson throws on invalid input', () {
      expect(
        () => LibraryFilterExtension.fromJson('invalid'),
        throwsArgumentError,
      );
    });

    test('displayName returns correct Vietnamese names', () {
      expect(LibraryFilter.mine.displayName, 'Của tôi');
      expect(LibraryFilter.saved.displayName, 'Đã lưu');
      expect(LibraryFilter.discover.displayName, 'Khám phá');
    });

    test('fromDisplayName returns correct enum values', () {
      expect(
        LibraryFilterExtension.fromDisplayName('Của tôi'),
        LibraryFilter.mine,
      );
      expect(
        LibraryFilterExtension.fromDisplayName('Đã lưu'),
        LibraryFilter.saved,
      );
      expect(
        LibraryFilterExtension.fromDisplayName('Khám phá'),
        LibraryFilter.discover,
      );
    });

    test('fromDisplayName throws on invalid input', () {
      expect(
        () => LibraryFilterExtension.fromDisplayName('Invalid'),
        throwsArgumentError,
      );
    });

    test('all enum values have valid properties', () {
      for (final filter in LibraryFilter.values) {
        expect(filter.toJson(), isNotEmpty);
        expect(filter.displayName, isNotEmpty);
      }
    });
  });
}
