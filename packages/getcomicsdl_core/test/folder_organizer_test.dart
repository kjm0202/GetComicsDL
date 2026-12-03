import 'dart:io';

import 'package:getcomics_core/getcomics_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('FolderOrganizer', () {
    test('sanitizes forbidden chars, trailing dots/spaces, and Windows reserved names', () {
      expect(
        FolderOrganizer.sanitizePathSegment('Batman: Year <One>? *Vol. 1... '),
        'Batman_ Year _One__ _Vol. 1',
      );
      expect(FolderOrganizer.sanitizePathSegment('CON.cbz'), '_CON.cbz');
      expect(FolderOrganizer.sanitizePathSegment('NUL'), '_NUL');
      expect(FolderOrganizer.sanitizePathSegment('   ...  '), 'untitled');
    });

    test('resolves all 4 organize modes and clamps long paths', () {
      const base = '/tmp/comics';
      expect(
        FolderOrganizer.resolveTargetPath(
          baseDir: base,
          mode: FolderOrganizeMode.flat,
          fileName: 'Batman #1.cbz',
          searchQuery: 'batman',
          postTitle: 'Batman (2026)',
        ),
        p.join(base, 'Batman #1.cbz'),
      );
      expect(
        FolderOrganizer.resolveTargetPath(
          baseDir: base,
          mode: FolderOrganizeMode.byQuery,
          fileName: 'Batman #1.cbz',
          searchQuery: 'batman: dark',
          postTitle: 'Batman (2026)',
        ),
        p.join(base, 'batman_ dark', 'Batman #1.cbz'),
      );
      expect(
        FolderOrganizer.resolveTargetPath(
          baseDir: base,
          mode: FolderOrganizeMode.byPost,
          fileName: 'Batman #1.cbz',
          searchQuery: 'batman',
          postTitle: 'Batman (2026)',
        ),
        p.join(base, 'Batman (2026)', 'Batman #1.cbz'),
      );
      expect(
        FolderOrganizer.resolveTargetPath(
          baseDir: base,
          mode: FolderOrganizeMode.byQueryAndPost,
          fileName: 'Batman #1.cbz',
          searchQuery: 'batman',
          postTitle: 'Batman (2026)',
        ),
        p.join(base, 'batman', 'Batman (2026)', 'Batman #1.cbz'),
      );

      final clamped = FolderOrganizer.resolveTargetPath(
        baseDir: base,
        mode: FolderOrganizeMode.byQueryAndPost,
        fileName: '${'A' * 160}.cbz',
        searchQuery: 'Q' * 80,
        postTitle: 'P' * 120,
        maxTotalPathLength: 180,
      );
      expect(clamped.length, lessThanOrEqualTo(180));
      expect(clamped, endsWith('.cbz'));
    });

    test('applies duplicate policies (skip, overwrite, rename)', () {
      final tempDir = Directory.systemTemp.createTempSync('gc_dup_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final existingPath = p.join(tempDir.path, 'Issue 1.cbz');
      File(existingPath).writeAsBytesSync([1, 2, 3, 4]);

      final skipRes = FolderOrganizer.resolveDuplicatePath(
        existingPath,
        DuplicatePolicy.skip,
      );
      expect(skipRes.shouldSkip, isTrue);

      final overwriteRes = FolderOrganizer.resolveDuplicatePath(
        existingPath,
        DuplicatePolicy.overwrite,
      );
      expect(overwriteRes.shouldSkip, isFalse);
      expect(overwriteRes.resolvedPath, existingPath);

      final renameRes = FolderOrganizer.resolveDuplicatePath(
        existingPath,
        DuplicatePolicy.rename,
      );
      expect(renameRes.shouldSkip, isFalse);
      expect(renameRes.resolvedPath, p.join(tempDir.path, 'Issue 1 (1).cbz'));
    });
  });
}
