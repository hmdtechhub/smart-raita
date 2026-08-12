import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/social_provider.dart';

/// Replaces SMCreatePostFragment. Image is attached by URL (no native
/// image-picker/storage-upload plugin wired in yet) -- see README for how
/// to add gallery upload once you connect Firebase Storage.
class CreatePostScreen extends StatefulWidget {
  final String userName;
  final String userEmail;
  const CreatePostScreen({super.key, required this.userName, required this.userEmail});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController();
  bool _posting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _posting = true);
    await context.read<SocialProvider>().createPost(
          name: widget.userName,
          userID: widget.userEmail,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          imageUrl: _imageCtrl.text.trim().isEmpty ? const [] : [_imageCtrl.text.trim()],
        );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share with the community')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. Great yield with drip irrigation'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'What do you want to share?', alignLabelWithHint: true),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Write something first' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageCtrl,
              decoration: const InputDecoration(labelText: 'Photo URL (optional)', hintText: 'https://…'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _posting ? null : _submit,
              child: _posting
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Post to Community'),
            ),
          ],
        ),
      ),
    );
  }
}
