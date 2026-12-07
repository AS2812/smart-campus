import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/profile_store.dart';
import '../widgets/page_list.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.darkMode,
    required this.changeTheme,
  });

  final User user;
  final bool darkMode;
  final Future<void> Function(bool) changeTheme;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _profile = profileDocument(widget.user).snapshots();
  bool _savingTheme = false;
  bool _signingOut = false;

  Future<void> _setTheme(bool value) async {
    setState(() => _savingTheme = true);
    try {
      await widget.changeTheme(value);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The theme could not be saved.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingTheme = false);
    }
  }

  Future<void> _logout() async {
    setState(() => _signingOut = true);
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not log out. Please try again.')),
        );
        setState(() => _signingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profile,
      builder: (context, snapshot) {
        final document = snapshot.data;
        final name = document?.data()?['name'] as String? ?? '';
        final photo = document?.data()?['photoUrl'] as String? ?? '';
        final email = widget.user.email ?? '';

        return PageList(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _ProfilePhoto(name: name, email: email, url: photo),
            ),
            const SizedBox(height: 16),
            if (name.isNotEmpty)
              Text(name, style: Theme.of(context).textTheme.headlineSmall),
            Text(email),
            const SizedBox(height: 12),
            if (snapshot.hasError)
              const Text('Profile could not be loaded.')
            else if (document == null)
              const Align(
                alignment: Alignment.centerLeft,
                child: CircularProgressIndicator(),
              )
            else if (!document.exists)
              const Text('Complete your profile by adding your name.'),
            if (document != null)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => _EditProfile(
                        user: widget.user,
                        name: name,
                        photoUrl: photo,
                        exists: document.exists,
                      ),
                    ),
                  ),
                  child: const Text('Edit profile'),
                ),
              ),
            const SizedBox(height: 16),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark mode'),
              value: widget.darkMode,
              onChanged: _savingTheme ? null : _setTheme,
            ),
            const Divider(),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _signingOut ? null : _logout,
                child: const Text('Log out'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.name,
    required this.email,
    required this.url,
  });

  final String name;
  final String email;
  final String url;

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = name.trim().isEmpty
        ? (email.isEmpty ? '?' : email.characters.first.toUpperCase())
        : words
              .take(2)
              .map((word) => word.characters.first)
              .join()
              .toUpperCase();
    final colors = Theme.of(context).colorScheme;
    final fallback = CircleAvatar(
      radius: 44,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: FittedBox(
          child: Text(initials, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );

    if (url.isEmpty) return fallback;

    return ClipOval(
      child: Image.network(
        url,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        width: 88,
        height: 88,
        fit: BoxFit.cover,
        semanticLabel: 'Profile photo',
        frameBuilder: (_, child, frame, sync) =>
            sync || frame != null ? child : fallback,
        errorBuilder: (_, error, stackTrace) => fallback,
      ),
    );
  }
}

class _EditProfile extends StatefulWidget {
  const _EditProfile({
    required this.user,
    required this.name,
    required this.photoUrl,
    required this.exists,
  });

  final User user;
  final String name;
  final String photoUrl;
  final bool exists;

  @override
  State<_EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<_EditProfile> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late final _photo = TextEditingController(text: widget.photoUrl);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _photo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });

    final name = _name.text.trim();
    final photo = _photo.text.trim();
    try {
      if (widget.exists) {
        await profileDocument(widget.user)
            .update({'name': name, 'photoUrl': photo})
            .timeout(const Duration(seconds: 15));
      } else {
        await createProfile(widget.user, name, photo);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Profile changes could not be confirmed. Check your internet connection.';
        });
      }
    }
  }

  String? _validatePhoto(String? value) {
    final text = value!.trim();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return 'Enter a valid image URL.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
        key: _form,
        child: PageList(
          children: [
            TextFormField(
              controller: _name,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: (value) =>
                  value!.trim().isEmpty ? 'Enter your name.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _photo,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Photo URL',
                helperText: 'Optional',
                counterText: '',
              ),
              keyboardType: TextInputType.url,
              autocorrect: false,
              maxLength: 2048,
              validator: _validatePhoto,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (_saving)
              const Center(child: CircularProgressIndicator())
            else
              FilledButton(onPressed: _save, child: const Text('Save profile')),
          ],
        ),
      ),
    );
  }
}
