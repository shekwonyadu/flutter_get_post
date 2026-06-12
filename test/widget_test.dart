import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rest_api_demo/main.dart';

void main() {
  testWidgets('loads posts and creates a post', (tester) async {
    final api = _FakeApi();

    await tester.pumpWidget(ApiDemoApp(api: api));
    await tester.pump();

    expect(find.text('GET response'), findsOneWidget);
    expect(find.text('first title'), findsOneWidget);
    expect(find.text('first body'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'New title');
    await tester.enterText(find.byType(TextField).last, 'New body');
    await tester.tap(find.text('Send POST'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Created post #101'), findsOneWidget);
    expect(find.text('New title'), findsOneWidget);
  });
}

class _FakeApi implements JsonPlaceholderApi {
  @override
  Future<List<Post>> fetchPosts({int limit = 10}) async {
    return const [
      Post(userId: 1, id: 1, title: 'first title', body: 'first body'),
    ];
  }

  @override
  Future<Post> createPost(CreatePostInput input) async {
    return Post(
      userId: input.userId,
      id: 101,
      title: input.title,
      body: input.body,
    );
  }

  @override
  void dispose() {}
}
