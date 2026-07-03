import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmacaoController = TextEditingController();

  bool _modoCadastro = false;
  bool _carregando = false;
  bool _ocultarSenha = true;
  String? _mensagemErro;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _confirmacaoController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      if (_modoCadastro) {
        await widget.authService.cadastrar(
          email: _emailController.text,
          senha: _senhaController.text,
        );
      } else {
        await widget.authService.entrar(
          email: _emailController.text,
          senha: _senhaController.text,
        );
      }
    } on FirebaseAuthException catch (erro) {
      if (mounted) {
        setState(() => _mensagemErro = _traduzirErro(erro.code));
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _mensagemErro = 'Não foi possível concluir a autenticação.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  String _traduzirErro(String codigo) {
    return switch (codigo) {
      'invalid-email' => 'Informe um e-mail válido.',
      'email-already-in-use' => 'Este e-mail já está cadastrado.',
      'weak-password' => 'A senha precisa ter pelo menos 6 caracteres.',
      'user-disabled' => 'Esta conta está desativada.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'E-mail ou senha incorretos.',
      'too-many-requests' => 'Muitas tentativas. Aguarde e tente novamente.',
      'network-request-failed' => 'Verifique sua conexão com a internet.',
      _ => 'Não foi possível autenticar. Tente novamente.',
    };
  }

  void _alternarModo() {
    setState(() {
      _modoCadastro = !_modoCadastro;
      _mensagemErro = null;
      _confirmacaoController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_user,
                            size: 72,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _modoCadastro ? 'Criar conta' : 'Entrar',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _modoCadastro
                                ? 'Cadastre-se para criar solicitações.'
                                : 'Acesse suas solicitações de validação.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _emailController,
                            autofillHints: const [AutofillHints.email],
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (valor) {
                              final email = valor?.trim() ?? '';
                              if (email.isEmpty || !email.contains('@')) {
                                return 'Informe um e-mail válido.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _senhaController,
                            autofillHints: const [AutofillHints.password],
                            obscureText: _ocultarSenha,
                            textInputAction: _modoCadastro
                                ? TextInputAction.next
                                : TextInputAction.done,
                            onFieldSubmitted: (_) {
                              if (!_modoCadastro) {
                                _enviar();
                              }
                            },
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                tooltip: _ocultarSenha
                                    ? 'Mostrar senha'
                                    : 'Ocultar senha',
                                onPressed: () {
                                  setState(() {
                                    _ocultarSenha = !_ocultarSenha;
                                  });
                                },
                                icon: Icon(
                                  _ocultarSenha
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                              ),
                            ),
                            validator: (valor) {
                              if ((valor ?? '').length < 6) {
                                return 'A senha deve ter pelo menos 6 caracteres.';
                              }
                              return null;
                            },
                          ),
                          if (_modoCadastro) ...[
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _confirmacaoController,
                              obscureText: _ocultarSenha,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _enviar(),
                              decoration: const InputDecoration(
                                labelText: 'Confirmar senha',
                                prefixIcon: Icon(Icons.lock_outline),
                                border: OutlineInputBorder(),
                              ),
                              validator: (valor) {
                                if (valor != _senhaController.text) {
                                  return 'As senhas não coincidem.';
                                }
                                return null;
                              },
                            ),
                          ],
                          if (_mensagemErro != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _mensagemErro!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _carregando ? null : _enviar,
                              child: _carregando
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      _modoCadastro ? 'Cadastrar' : 'Entrar',
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _carregando ? null : _alternarModo,
                            child: Text(
                              _modoCadastro
                                  ? 'Já tenho uma conta'
                                  : 'Criar uma conta',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
