import 'package:cached_video_thumbnail_example/playground_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Playground starts with the bundled landscape at time zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PlaygroundPage())),
    );

    expect(find.text('landscape.mp4'), findsOneWidget);
    expect(find.text('0s'), findsOneWidget);
  });
}
