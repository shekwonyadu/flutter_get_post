import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ApiDemoApp());
}

class ApiDemoApp extends StatelessWidget {
  const ApiDemoApp({super.key, this.api});

  final JsonPlaceholderApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'REST API Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2563eb)),
        useMaterial3: true,
      ),
      home: PostsPage(api: api),
    );
  }
}

class PostsPage extends StatefulWidget {
  const PostsPage({super.key, this.api});

  final JsonPlaceholderApi? api;

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  late final JsonPlaceholderApi _api;
  late final bool _ownsApi;
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  List<Post> _posts = const [];
  Post? _createdPost;
  String? _errorMessage;
  bool _isFetching = false;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? JsonPlaceholderApi();
    _ownsApi = widget.api == null;
    _fetchPosts();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    if (_ownsApi) {
      _api.dispose();
    }
    super.dispose();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _isFetching = true;
      _errorMessage = null;
    });

    try {
      final posts = await _api.fetchPosts(limit: 12);
      if (!mounted) return;
      setState(() => _posts = posts);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isFetching = false);
      }
    }
  }

  Future<void> _createPost() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      setState(() {
        _errorMessage = 'Add a title and body before sending the POST request.';
      });
      return;
    }

    setState(() {
      _isPosting = true;
      _errorMessage = null;
      _createdPost = null;
    });

    try {
      final createdPost = await _api.createPost(
        CreatePostInput(title: title, body: body, userId: 1),
      );
      if (!mounted) return;
      setState(() {
        _createdPost = createdPost;
        _titleController.clear();
        _bodyController.clear();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter GET + POST'),
        actions: [
          IconButton(
            tooltip: 'Refresh posts',
            onPressed: _isFetching ? null : _fetchPosts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _RequestComposer(
              titleController: _titleController,
              bodyController: _bodyController,
              isPosting: _isPosting,
              onSubmit: _createPost,
            ),
            const SizedBox(height: 16),
            if (_createdPost != null)
              _CreatedPostBanner(post: _createdPost!)
            else
              const SizedBox.shrink(),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              _ErrorBanner(message: _errorMessage!),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'GET response',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                if (_isFetching)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_isFetching && _posts.isEmpty)
              const Text('No posts loaded yet.')
            else
              ..._posts.map((post) => _PostTile(post: post)),
          ],
        ),
      ),
    );
  }
}

class _RequestComposer extends StatelessWidget {
  const _RequestComposer({
    required this.titleController,
    required this.bodyController,
    required this.isPosting,
    required this.onSubmit,
  });

  final TextEditingController titleController;
  final TextEditingController bodyController;
  final bool isPosting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('POST request', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bodyController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Body',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: isPosting ? null : onSubmit,
              icon: isPosting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(isPosting ? 'Sending...' : 'Send POST'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatedPostBanner extends StatelessWidget {
  const _CreatedPostBanner({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline),
        title: Text('Created post #${post.id}'),
        subtitle: Text(post.title),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: const Text('Request failed'),
        subtitle: Text(message),
      ),
    );
  }
}

class _PostTile extends StatelessWidget {
  const _PostTile({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${post.id}')),
        title: Text(post.title),
        subtitle: Text(post.body),
      ),
    );
  }
}

class JsonPlaceholderApi {
  JsonPlaceholderApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static final Uri _postsUri = Uri.parse(
    'https://jsonplaceholder.typicode.com/posts',
  );

  Future<List<Post>> fetchPosts({int limit = 10}) async {
    final response = await _client.get(_postsUri);

    if (response.statusCode != 200) {
      throw ApiException('GET failed with status ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const ApiException('GET response was not a JSON list.');
    }

    return decoded
        .take(limit)
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Post> createPost(CreatePostInput input) async {
    final response = await _client.post(
      _postsUri,
      headers: const {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode != 201) {
      throw ApiException('POST failed with status ${response.statusCode}.');
    }

    return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  void dispose() {
    _client.close();
  }
}

class Post {
  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  final int userId;
  final int id;
  final String title;
  final String body;
}

class CreatePostInput {
  const CreatePostInput({
    required this.title,
    required this.body,
    required this.userId,
  });

  final String title;
  final String body;
  final int userId;

  Map<String, dynamic> toJson() {
    return {'title': title, 'body': body, 'userId': userId};
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
