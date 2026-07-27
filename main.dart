// main.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotels App',
      home: const LoginScreen(),
    );
  }
}

/// -------------------- LOGIN SCREEN --------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  String? error;

  void login() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ApiService.login(
        usernameController.text.trim(),
        passwordController.text,
      );

      final token = result['token'];
      final user = result['user'];

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HotelsScreen(token: token, user: user),
        ),
      );
    } catch (e) {
      setState(() {
        error = 'Login failed. Check your username/password.';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : login,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Login'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
              child: const Text("Don't have an account? Register"),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- REGISTER SCREEN --------------------
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  String? error;

  void register() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ApiService.register(
        usernameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );

      final token = result['token'];
      final user = result['user'];

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HotelsScreen(token: token, user: user),
        ),
      );
    } catch (e) {
      setState(() {
        error = 'Registration failed. Try a different username.';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : register,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Register'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- HOTELS SCREEN (protected, CRUD) --------------------
class HotelsScreen extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const HotelsScreen({super.key, required this.token, required this.user});

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  List<dynamic> hotels = [];
  bool loading = false;

  final nameController = TextEditingController();
  final addressController = TextEditingController();
  final priceController = TextEditingController();

  int? editingId; // null = adding new, not null = editing that hotel's id

  @override
  void initState() {
    super.initState();
    loadHotels();
  }

  void loadHotels() async {
    setState(() => loading = true);
    try {
      hotels = await ApiService.getHotels(widget.token);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load hotels')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void saveHotel() async {
    final name = nameController.text;
    final address = addressController.text;
    final price = double.tryParse(priceController.text) ?? 0.0;

    try {
      if (editingId == null) {
        await ApiService.createHotel(widget.token, name, address, price);
      } else {
        await ApiService.updateHotel(
            widget.token, editingId!, name, address, price);
      }
      clearForm();
      loadHotels();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save hotel')),
        );
      }
    }
  }

  void deleteHotel(int id) async {
    try {
      await ApiService.deleteHotel(widget.token, id);
      loadHotels();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete hotel')),
        );
      }
    }
  }

  void loadHotelIntoForm(dynamic hotel) {
    nameController.text = hotel['name'] ?? '';
    addressController.text = hotel['address'] ?? '';
    priceController.text = hotel['price'].toString();
    editingId = hotel['id'];
    setState(() {});
  }

  void clearForm() {
    nameController.clear();
    addressController.clear();
    priceController.clear();
    editingId = null;
    setState(() {});
  }

  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(token: widget.token, user: widget.user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hotels - ${widget.user['username'] ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: openProfile,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: saveHotel,
                    child: Text(editingId == null ? 'Add Hotel' : 'Update Hotel'),
                  ),
                ),
                if (editingId != null) ...[
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: clearForm,
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: hotels.length,
                      itemBuilder: (context, index) {
                        final hotel = hotels[index];
                        return ListTile(
                          title: Text(hotel['name'] ?? ''),
                          subtitle: Text(
                              '${hotel['address'] ?? ''} - \u20b9${hotel['price']}'),
                          onTap: () => loadHotelIntoForm(hotel),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => deleteHotel(hotel['id']),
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

/// -------------------- PROFILE SCREEN --------------------
class ProfileScreen extends StatefulWidget {
  final String token;
  final Map<String, dynamic> user;

  const ProfileScreen({super.key, required this.token, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Map<String, dynamic> user;
  bool loading = false;

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    user = widget.user;
    firstNameController.text = user['first_name'] ?? '';
    lastNameController.text = user['last_name'] ?? '';
    refreshProfile();
  }

  void refreshProfile() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.getProfile(widget.token);
      setState(() {
        user = data;
        firstNameController.text = user['first_name'] ?? '';
        lastNameController.text = user['last_name'] ?? '';
      });
    } catch (_) {
      // ignore refresh errors, keep showing existing data
    } finally {
      setState(() => loading = false);
    }
  }

  void saveProfile() async {
    setState(() => loading = true);
    try {
      final data = await ApiService.updateProfile(widget.token, {
        'first_name': firstNameController.text,
        'last_name': lastNameController.text,
      });
      setState(() => user = data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update profile')),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Username: ${user['username'] ?? ''}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('Email: ${user['email'] ?? ''}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: firstNameController,
                    decoration: const InputDecoration(labelText: 'First Name'),
                  ),
                  TextField(
                    controller: lastNameController,
                    decoration: const InputDecoration(labelText: 'Last Name'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      child: const Text('Save Profile'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}