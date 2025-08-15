// lib/main.dart
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Petugas CRUD',
      home: LoginPage(),
    );
  }
}

// ==================== LOGIN PAGE ====================
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final api = ApiService();

  bool _loading = false;

  void _login() async {
    setState(() => _loading = true);
    try {
      await api.login(_emailController.text, _passwordController.text);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PetugasPage(api: api)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login Admin')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email')),
            TextField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true),
            SizedBox(height: 20),
            _loading
                ? CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: Text('Login')),
          ],
        ),
      ),
    );
  }
}

// ==================== PETUGAS PAGE ====================
class PetugasPage extends StatefulWidget {
  final ApiService api;
  PetugasPage({required this.api});
  @override
  _PetugasPageState createState() => _PetugasPageState();
}

class _PetugasPageState extends State<PetugasPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  List<dynamic> _petugasList = [];
  bool _loading = false;

  void _refreshList() async {
    setState(() => _loading = true);
    try {
      final list = await widget.api.getPetugas();
      setState(() => _petugasList = list);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _createPetugas() async {
    try {
      await widget.api.createPetugas(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
      );
      _usernameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _refreshList();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _deletePetugas(String id) async {
    await widget.api.deletePetugas(id);
    _refreshList();
  }

  void _updatePetugas(String id) async {
    await widget.api.updatePetugas(id,
        username: 'Updated_${DateTime.now().millisecondsSinceEpoch}');
    _refreshList();
  }

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Petugas CRUD')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Tambah Petugas',
                style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
                controller: _usernameController,
                decoration: InputDecoration(labelText: 'Username')),
            TextField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email')),
            TextField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true),
            ElevatedButton(
                onPressed: _createPetugas, child: Text('Buat Petugas')),
            SizedBox(height: 20),
            Text('Daftar Petugas',
                style: TextStyle(fontWeight: FontWeight.bold)),
            _loading
                ? CircularProgressIndicator()
                : Expanded(
                    child: ListView.builder(
                      itemCount: _petugasList.length,
                      itemBuilder: (_, index) {
                        final petugas = _petugasList[index];
                        return ListTile(
                          title: Text(petugas['username']),
                          subtitle: Text(petugas['email']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: Icon(Icons.edit),
                                  onPressed: () =>
                                      _updatePetugas(petugas['id'])),
                              IconButton(
                                  icon: Icon(Icons.delete),
                                  onPressed: () =>
                                      _deletePetugas(petugas['id'])),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
