import 'package:chat_app_flutter/domain/usecases/send_brodcast_message.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/signup_user_case.dart';
import '../../domain/usecases/get_users.dart';
import '../../domain/usecases/get_messages_between_users.dart';
import '../../domain/usecases/send_message.dart';
import 'home_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final GetUsersUserCase getUsersUseCase;
  final GetMessagesBetweenUsersUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final SendBrodcastMessage sendBrodcastMessage;

  const LoginPage({
    super.key,
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.getUsersUseCase,
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    required this.sendBrodcastMessage,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  void _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      User user = await widget.loginUseCase.execute(
        _usernameController.text.trim(),
        _passwordController.text.trim(),
      );

      setState(() => _isLoading = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(
            currentUser: user,
            getUsersUseCase: widget.getUsersUseCase,
            getMessagesUseCase: widget.getMessagesUseCase,
            sendMessageUseCase: widget.sendMessageUseCase,
            sendBrodcastMessage: widget.sendBrodcastMessage,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll("Exception: ", "");
      });
    }
  }

  void _goToSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignUpPage(signUpUseCase: widget.signUpUseCase),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: const Text('Login')),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: _goToSignUp,
              child: const Text(
                "Don't have an account? Sign Up",
                style: TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
