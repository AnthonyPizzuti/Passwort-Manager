import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PasswortManagerApp());
}

class PasswortManagerApp extends StatelessWidget {
  const PasswortManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeBox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const AuthCheck(),
    );
  }
}

class Account {
  String name;
  String email;
  String id;
  String nummer;
  String passwort;

  Account({
    required this.name,
    required this.email,
    required this.id,
    required this.nummer,
    required this.passwort,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'id': id,
    'nummer': nummer,
    'passwort': passwort,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    id: json['id'] ?? '',
    nummer: json['nummer'] ?? '',
    passwort: json['passwort'] ?? '',
  );
}

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  final LocalAuthentication auth = LocalAuthentication();

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      authenticated = await auth.authenticate(
        localizedReason: 'Bitte entsperren, um deine Passwörter zu sehen',
      );
    } catch (e) {
      debugPrint("Authentifizierungsfehler: $e");
    }

    if (authenticated && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AccountListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Colors.blueGrey[900]!, Colors.black],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 100, color: Colors.blueAccent),
            const SizedBox(height: 20),
            const Text(
              "SafeBox",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton.icon(
              onPressed: _authenticate,
              icon: const Icon(Icons.lock_open),
              label: const Text("App entsperren"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  final _storage = const FlutterSecureStorage();
  List<Account> _meineAccounts = [];
  bool _obscurePassword = true; // Für das "Auge"

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final idController = TextEditingController();
  final nummerController = TextEditingController();
  final pwController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    String? data = await _storage.read(key: 'accounts_key');
    if (data != null) {
      Iterable decoded = jsonDecode(data);
      setState(() {
        _meineAccounts = decoded.map((item) => Account.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveAccounts() async {
    String encoded = jsonEncode(_meineAccounts.map((a) => a.toJson()).toList());
    await _storage.write(key: 'accounts_key', value: encoded);
  }

  void _deleteAccount(int index) {
    setState(() {
      _meineAccounts.removeAt(index);
    });
    _saveAccounts();
    Navigator.pop(context);
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Kopiert!"),
        backgroundColor: Colors.blueAccent,
        duration: Duration(seconds: 1),
      ),
    );
  }

  // Gemeinsame Funktion für Neu & Bearbeiten
  void _showAccountDialog({Account? account, int? index}) {
    if (account != null) {
      nameController.text = account.name;
      emailController.text = account.email;
      idController.text = account.id;
      nummerController.text = account.nummer;
      pwController.text = account.passwort;
    } else {
      _clearControllers();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // StatefulBuilder wird benötigt, damit das Auge im Dialog funktioniert
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(account == null ? "Neuer Account" : "Account bearbeiten"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "E-Mail"),
                ),
                TextField(
                  controller: idController,
                  decoration: const InputDecoration(labelText: "ID"),
                ),
                TextField(
                  controller: nummerController,
                  decoration: const InputDecoration(labelText: "Nummer"),
                ),
                TextField(
                  controller: pwController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "Passwort",
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () => setStateDialog(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Abbrechen"),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  setState(() {
                    final newAcc = Account(
                      name: nameController.text,
                      email: emailController.text,
                      id: idController.text,
                      nummer: nummerController.text,
                      passwort: pwController.text,
                    );
                    if (index == null) {
                      _meineAccounts.add(newAcc);
                    } else {
                      _meineAccounts[index] = newAcc;
                    }
                  });
                  _saveAccounts();
                  Navigator.pop(context);
                  if (index != null)
                    Navigator.pop(
                      context,
                    ); // Schließt auch das Detail-Sheet beim Bearbeiten
                }
              },
              child: const Text("Speichern"),
            ),
          ],
        ),
      ),
    );
  }

  void _clearControllers() {
    nameController.clear();
    emailController.clear();
    idController.clear();
    nummerController.clear();
    pwController.clear();
    _obscurePassword = true;
  }

  void _showDetails(Account acc, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  acc.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orangeAccent),
                      onPressed: () =>
                          _showAccountDialog(account: acc, index: index),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => _deleteAccount(index),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 30),
            _infoTile(Icons.email, "E-Mail", acc.email),
            _infoTile(Icons.person, "ID", acc.id),
            _infoTile(Icons.phone, "Nummer", acc.nummer),
            _infoTile(Icons.lock, "Passwort", acc.passwort, isPW: true),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(
    IconData icon,
    String label,
    String value, {
    bool isPW = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      subtitle: Text(
        value.isEmpty ? "-" : value,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isPW ? Colors.greenAccent : Colors.white,
        ),
      ),
      trailing: value.isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.copy, size: 20, color: Colors.white54),
              onPressed: () => _copyToClipboard(value),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SafeBox"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAccountDialog(),
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _meineAccounts.isEmpty
          ? const Center(
              child: Text(
                "Keine Accounts gespeichert.",
                style: TextStyle(color: Colors.white54),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: _meineAccounts.length,
                itemBuilder: (context, index) {
                  final acc = _meineAccounts[index];
                  return InkWell(
                    onTap: () => _showDetails(acc, index),
                    borderRadius: BorderRadius.circular(15),
                    child: Card(
                      color: Colors.blueGrey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 8,
                      child: Center(
                        child: Text(
                          acc.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
