import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class ServerConfigScreen extends StatefulWidget {
  const ServerConfigScreen({super.key});

  @override
  State<ServerConfigScreen> createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serverUrlController = TextEditingController();
  bool _isValidating = false;
  
  @override
  void initState() {
    super.initState();
    _loadSavedUrl();
  }
  
  Future<void> _loadSavedUrl() async {
    // Загружаем сохранённый URL из BLoC если есть
    final authState = context.read<AuthBloc>().state;
    
    // Можно получить из ConfigRepository через BLoC
    // Пока оставим пустым или добавим в AuthState
  }
  
  Future<void> _validateAndSave() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isValidating = true);
    
    try {
      final url = _serverUrlController.text.trim();
      
      // Отправляем событие в AuthBloc
      context.read<AuthBloc>().add(ServerUrlChanged(url));
      
      // После успешного сохранения роутер автоматически перенаправит на /login
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isValidating = false);
      }
    }
  }
  
  @override
  void dispose() {
    _serverUrlController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Image(
                    image: AssetImage('assets/logo.webp'),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16),
                  
                  Text(
                    'Enter your NextBox server address',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32),
                  
                  // Server URL Field
                  TextFormField(
                    controller: _serverUrlController,
                    decoration: InputDecoration(
                      labelText: 'Server URL',
                      labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                      hintText: 'https://nextbox.example.com',
                      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                      prefixIcon: Icon(Icons.dns),
                      border: OutlineInputBorder(),
                      helperText: 'Your NextBox server address',
                    ),
                    keyboardType: TextInputType.url,
                    autofocus: true,
                    enabled: !_isValidating,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter server URL';
                      }
                      
                      final uri = Uri.tryParse(value.trim());
                      if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                        return 'Invalid URL format';
                      }
                      
                      if (uri.scheme != 'https' && uri.scheme != 'http') {
                        return 'URL must start with http:// or https://';
                      }
                      
                      return null;
                    },
                    onFieldSubmitted: (_) => _validateAndSave(),
                  ),
                  SizedBox(height: 24),
                  
                  // Save Button
                  ElevatedButton(
                    onPressed: _isValidating ? null : _validateAndSave,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isValidating
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text('Continue'),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Help text
                  Row(
                    children: [
                      Text(
                        'У вас нет сервера? ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                        
                      ),
                      TextButton(
                        onPressed: _launchURL,
                        style: ButtonStyle(
                          overlayColor: WidgetStateProperty.all(Colors.transparent),
                          // Это уберет и hover, и splash (эффект нажатия)
                        ),
                        child: Text('Инструкция по установке сервера',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _launchURL() async {
    var url = Uri.parse('https://docs.next-box.ru/platform/admin/install/docker-compose');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      throw 'Не возможно открыть $url';
    }
  }
}