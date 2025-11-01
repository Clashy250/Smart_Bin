import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_bin1/models/registered_user.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _userIdCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  String _priority = 'user';
  bool _saving = false;

  static const _prefsKey = 'registered_users';

  Future<bool> _isAlreadyRegistered(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_prefsKey) ?? [];
    for (var s in existing) {
      try {
        final Map<String, dynamic> m = json.decode(s);
        if ((m['userId'] as String) == userId) return true;
      } catch (_) {}
    }
    return false;
  }

  Future<void> _saveUser(RegisteredUser user) async {
    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_prefsKey) ?? [];
    existing.add(json.encode(user.toJson()));
    await prefs.setStringList(_prefsKey, existing);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('User ${user.username} saved')));
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _userIdCtrl.dispose();
    _usernameCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add User')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _userIdCtrl,
                decoration: const InputDecoration(labelText: 'User ID'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter User ID' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter username' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone Number'),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter phone' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter password';
                  if (v.trim().length < 4) return 'Password too short';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                items: const [
                  DropdownMenuItem(value: 'user', child: Text('User')),
                  DropdownMenuItem(value: 'driver', child: Text('Driver')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 'user'),
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        final id = _userIdCtrl.text.trim();
                        final already = await _isAlreadyRegistered(id);
                        if (!mounted) return;
                        if (already) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('User with id $id already exists'),
                            ),
                          );
                          return;
                        }
                        final user = RegisteredUser(
                          userId: id,
                          username: _usernameCtrl.text.trim(),
                          password: _passwordCtrl.text.trim(),
                          name: _nameCtrl.text.trim(),
                          phone: _phoneCtrl.text.trim(),
                          priority: _priority,
                          addedAt: DateTime.now(),
                        );
                        await _saveUser(user);
                      },
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text('Add User'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
