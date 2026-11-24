import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'quotes.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var online = false;
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    online = true;
  } catch (_) {/* Offline preview. */}
  runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: QuotesPage(online: online)));
}

class QuotesPage extends StatefulWidget {
  const QuotesPage({super.key, required this.online});
  final bool online;
  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  String category = 'Motivation', quote = localQuote('Motivation');
  bool busy = false;
  final local = <String>{};
  String status = 'Local quote';
  Future<void> generate() async {
    setState(() {
      busy = true;
      status = 'Loading';
    });
    final selected = category;
    try {
      if (!widget.online || FirebaseAuth.instance.currentUser == null) {
        throw StateError('Offline');
      }
      final result = await FirebaseFunctions.instance
          .httpsCallable('dailyQuote')
          .call({'category': selected});
      final text = (result.data as Map)['quote'] as String;
      if (mounted) {
        setState(() {
          quote = text;
          status = 'AI daily quote';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          quote = localQuote(selected);
          status = 'Local fallback';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> login() async {
    final email = TextEditingController(), password = TextEditingController();
    final action = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Account'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: email,
                      decoration: const InputDecoration(labelText: 'Email')),
                  TextField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, 'login'),
                      child: const Text('Sign in')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, 'register'),
                      child: const Text('Register'))
                ]));
    try {
      if (action == 'login') {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email.text.trim(), password: password.text);
      } else if (action == 'register') {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email.text.trim(), password: password.text);
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Authentication failed. Check credentials.')));
      }
    } finally {
      email.dispose();
      password.dispose();
    }
  }

  Future<void> save() async {
    final uid = widget.online ? FirebaseAuth.instance.currentUser?.uid : null;
    try {
      if (uid == null) {
        setState(() => local.add(quote));
      } else {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('favorites')
            .add({
          'quote': quote,
          'category': category,
          'createdAt': FieldValue.serverTimestamp()
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Saved')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not save')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = widget.online ? FirebaseAuth.instance.currentUser?.uid : null;
    return Scaffold(
        appBar: AppBar(title: const Text('My Daily Quotes'), actions: [
          if (widget.online)
            TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (uid == null) {
                          await login();
                        } else {
                          await FirebaseAuth.instance.signOut();
                          if (mounted) setState(() {});
                        }
                      },
                child: Text(uid == null ? 'Sign in' : 'Sign out'))
        ]),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Text(status),
          DropdownButton<String>(
              value: category,
              items: fallback.keys
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: busy
                  ? null
                  : (c) => setState(() {
                        category = c!;
                        quote = localQuote(category);
                        status = 'Local quote';
                      })),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(quote,
                      style: Theme.of(context).textTheme.headlineMedium))),
          FilledButton(
              onPressed: busy ? null : generate,
              child: Text(busy ? 'Loading…' : 'Get daily quote')),
          OutlinedButton(
              onPressed: busy ? null : save,
              child: const Text('Save favorite')),
          const SizedBox(height: 24),
          const Text('Favorites'),
          if (uid == null)
            ...local.map((q) => ListTile(
                title: Text(q),
                trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => setState(() => local.remove(q)))))
          else
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('favorites')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Could not load favorites');
                  }
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return Column(
                      children: snapshot.data!.docs
                          .map((d) => ListTile(
                              title: Text(d.data()['quote'] as String),
                              trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    try {
                                      await d.reference.delete();
                                    } catch (_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                                content:
                                                    Text('Delete failed')));
                                      }
                                    }
                                  })))
                          .toList());
                })
        ]));
  }
}
