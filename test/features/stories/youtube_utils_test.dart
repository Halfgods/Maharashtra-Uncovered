import 'package:flutter_test/flutter_test.dart';
import 'package:maharashtra_uncovered/features/stories/youtube_utils.dart';

void main() {
  test('extracts ids from common YouTube URL shapes', () {
    expect(
      youTubeVideoId('https://www.youtube.com/watch?v=qN1O-71as1I'),
      'qN1O-71as1I',
    );
    expect(youTubeVideoId('https://youtu.be/qN1O-71as1I'), 'qN1O-71as1I');
    expect(
      youTubeVideoId('https://www.youtube.com/shorts/qN1O-71as1I'),
      'qN1O-71as1I',
    );
    expect(
      youTubeVideoId('https://www.youtube.com/embed/qN1O-71as1I'),
      'qN1O-71as1I',
    );
    expect(youTubeVideoId('https://example.com/story'), isNull);
    expect(youTubeVideoId('not a url'), isNull);
  });

  test('builds inline embed and watch URLs', () {
    final embed = youTubeEmbedUri(
      'https://www.youtube.com/watch?v=qN1O-71as1I',
    );
    expect(embed?.host, 'www.youtube.com');
    expect(embed?.path, '/embed/qN1O-71as1I');
    expect(embed?.queryParameters['playsinline'], '1');

    final watch = youTubeWatchUri('https://youtu.be/qN1O-71as1I');
    expect(watch?.path, '/watch');
    expect(watch?.queryParameters['v'], 'qN1O-71as1I');
  });
}
