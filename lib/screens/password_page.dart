import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import 'password_create_page.dart';

class PasswordPage extends StatefulWidget {
  const PasswordPage({super.key});

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  List<Map<String, String>> savedPasswords = [];

  Map<String, String>? _recentlyDeletedEntry;
  int? _recentlyDeletedIndex;

  @override
  void initState() {
    super.initState();
    _loadPasswords();
  }

  Future<void> _loadPasswords() async {
    final prefs = await SharedPreferences.getInstance();
    final savedJsonList = prefs.getStringList('savedPasswords') ?? [];
    setState(() {
      savedPasswords = savedJsonList
          .map((jsonStr) => Map<String, String>.from(json.decode(jsonStr)))
          .toList();
    });
  }

  Future<void> _savePasswords() async {
    final prefs = await SharedPreferences.getInstance();
    final savedJsonList =
        savedPasswords.map((map) => json.encode(map)).toList();
    await prefs.setStringList('savedPasswords', savedJsonList);
  }

  void _goToCreateOrEditPassword({
    Map<String, String>? existingEntry,
    int? index,
  }) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PasswordCreatePage(existingEntry: existingEntry),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        if (index != null) {
          savedPasswords[index] = result;
        } else {
          savedPasswords.add(result);
        }
      });
      await _savePasswords();
    }
  }

  Color _colorFromHex(String hexColor) {
    var hex = hexColor.toUpperCase().replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  Future<void> _confirmDelete(BuildContext ctx, int index) async {
    final site = savedPasswords[index]['site'] ?? '';
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: const Text('Conferma eliminazione'),
        content: Text('Eliminare la password per "$site"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('Annulla'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _deleteEntry(index);
    } else {
      Slidable.of(ctx)?.close();
    }
  }

  Future<void> _deleteEntry(int index) async {
    setState(() {
      _recentlyDeletedEntry = Map<String, String>.from(savedPasswords[index]);
      _recentlyDeletedIndex = index;
      savedPasswords.removeAt(index);
    });
    await _savePasswords();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Password per ${_recentlyDeletedEntry?['site'] ?? ''} eliminata',
        ),
        action: SnackBarAction(
          label: 'Annulla',
          onPressed: () async {
            if (_recentlyDeletedEntry != null &&
                _recentlyDeletedIndex != null) {
              setState(() {
                savedPasswords.insert(
                  _recentlyDeletedIndex!,
                  _recentlyDeletedEntry!,
                );
                _recentlyDeletedEntry = null;
                _recentlyDeletedIndex = null;
              });
              await _savePasswords();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: savedPasswords.isEmpty
          ? Center(
              child: Text(
                "Nessuna password salvata",
                style: theme.textTheme.bodyMedium,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: savedPasswords.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = savedPasswords[index];
                final site = entry['site'] ?? '';
                final username = entry['username'] ?? '';
                final pwd = entry['password'] ?? '';
                final colorHex = entry['color'] ?? '#2196F3';
                final borderColor = _colorFromHex(colorHex);

                return Slidable(
                  key: ValueKey('$site-$index'),
                  endActionPane: ActionPane(
                    motion: const DrawerMotion(),
                    extentRatio: 0.25,
                    children: [
                      SlidableAction(
                        onPressed: (ctx) => _confirmDelete(ctx, index),
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        icon: Icons.delete,
                        label: 'Elimina',
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: borderColor, width: 3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      title: Text(site, style: theme.textTheme.titleMedium),
                      subtitle: Text(
                        username.isNotEmpty ? "$username\n$pwd" : pwd,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      isThreeLine: username.isNotEmpty,
                      trailing: IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: pwd));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Password per $site copiata"),
                            ),
                          );
                        },
                      ),
                      onTap: () => _goToCreateOrEditPassword(
                        existingEntry: entry,
                        index: index,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _goToCreateOrEditPassword(),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
