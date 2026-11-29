import 'package:flutter_test/flutter_test.dart';
import 'package:cached_video_thumbnail/cached_video_thumbnail.dart';
import 'package:cached_video_thumbnail_example/demo_catalog.dart';

void main() {
  final sections = buildDemoSections();
  final entries = [for (final s in sections) ...s.entries];

  test('every entry has a valid spec', () {
    for (final entry in entries) {
      expect(
        () => entry.spec.validate(),
        returnsNormally,
        reason: '"${entry.label}" must carry a valid spec',
      );
    }
  });

  test('labels are unique so tiles are identifiable', () {
    final labels = entries.map((e) => e.label).toList();
    expect(labels.toSet(), hasLength(labels.length));
  });

  test('section titles are unique and every section has entries', () {
    final titles = sections.map((s) => s.title).toList();
    expect(titles.toSet(), hasLength(titles.length));
    for (final section in sections) {
      expect(section.entries, isNotEmpty, reason: section.title);
    }
  });

  test('the gallery covers assets, direct links, HLS, and failures', () {
    expect(entries.whereType<Object>(), isNotEmpty);
    expect(
      entries.where((e) => e.source is AssetVideoSource && !e.expectFailure),
      isNotEmpty,
    );
    expect(
      entries.where((e) => e.source is NetworkVideoSource && !e.expectFailure),
      isNotEmpty,
    );
    expect(
      entries.where(
        (e) =>
            e.source is NetworkVideoSource &&
            (e.source as NetworkVideoSource).url.path.endsWith('.m3u8'),
      ),
      isNotEmpty,
      reason: 'an HLS stream entry must be present',
    );
    expect(
      entries.where((e) => e.expectFailure),
      hasLength(greaterThanOrEqualTo(3)),
      reason: '404, non-video, and missing asset error tiles',
    );
  });

  test('the gallery exercises every ThumbnailSpec knob', () {
    expect(entries.where((e) => e.spec.exact), isNotEmpty);
    expect(
      entries.where((e) => e.spec.format == ThumbnailFormat.png),
      isNotEmpty,
    );
    expect(
      entries.map((e) => e.spec.quality).toSet().length,
      greaterThan(1),
      reason: 'multiple JPEG quality levels',
    );
    expect(
      entries.where((e) => e.spec.maxWidth == 0 && e.spec.maxHeight == 0),
      isNotEmpty,
      reason: 'an unconstrained entry',
    );
    expect(
      entries.map((e) => e.spec.position).toSet().length,
      greaterThan(2),
      reason: 'several distinct positions',
    );
  });

  test('all network sources use https', () {
    for (final entry in entries) {
      final source = entry.source;
      if (source is NetworkVideoSource) {
        expect(source.url.scheme, 'https', reason: entry.label);
      }
    }
  });

  test('the three direct videos keep their sources and seek settings', () {
    final directVideos = [
      for (final entry in entries)
        if (entry.source case NetworkVideoSource(:final url)
            when !entry.expectFailure)
          (
            url.host,
            url.pathSegments.last,
            entry.spec.position.inSeconds,
            entry.spec.exact,
          ),
    ];
    expect(
      directVideos,
      unorderedEquals([
        ('media.githubusercontent.com', 'BigBuckBunny_320x180.mp4', 10, false),
        ('raw.githubusercontent.com', 'exact_seek.m4v', 30, true),
        ('archive.org', 'big_buck_bunny_720p_h264.mov', 60, false),
      ]),
    );
    expect(
      Uri.parse(exactSeekM4vUrl).path,
      matches(
        r'^/omar-hanafy/cached_video_thumbnail/[0-9a-f]{40}/tool/fixtures/exact_seek\.m4v$',
      ),
    );
    expect(
      Uri.parse(bbbMp4Url).path,
      matches(
        r'^/media/livekit/media-samples/[0-9a-f]{40}/BigBuckBunny_320x180\.mp4$',
      ),
    );
  });
}
