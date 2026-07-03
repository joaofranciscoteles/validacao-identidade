import 'package:flutter/material.dart';

import '../models/public_validation_request.dart';
import '../services/public_validation_service.dart';
import 'home_screen.dart';

class PublicValidationScreen extends StatefulWidget {
  const PublicValidationScreen({super.key, required this.token});

  final String token;

  @override
  State<PublicValidationScreen> createState() => _PublicValidationScreenState();
}

class _PublicValidationScreenState extends State<PublicValidationScreen> {
  final PublicValidationService _service = PublicValidationService();
  late final Future<PublicValidationRequest?> _request;

  @override
  void initState() {
    super.initState();
    _request = _service.findByToken(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Solicitação de validação'),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<PublicValidationRequest?>(
        future: _request,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const _UnavailableState(
              icon: Icons.cloud_off,
              title: 'Não foi possível verificar o link',
              message: 'Confira sua conexão e tente abrir o link novamente.',
            );
          }

          final request = snapshot.data;
          if (request == null) {
            return const _UnavailableState(
              icon: Icons.link_off,
              title: 'Link inválido',
              message: 'Esta solicitação não foi encontrada.',
            );
          }

          if (!request.isAvailable) {
            final isRevoked = request.status == 'revoked';
            final isCompleted = request.status == 'completed';

            return _UnavailableState(
              icon: isRevoked
                  ? Icons.block
                  : isCompleted
                  ? Icons.check_circle
                  : Icons.schedule,
              title: isRevoked
                  ? 'Link revogado'
                  : isCompleted
                  ? 'Validação concluída'
                  : 'Link expirado',
              message: isCompleted
                  ? 'A localização desta solicitação já foi enviada.'
                  : 'Solicite um novo link para continuar.',
            );
          }

          return _buildConsent(request);
        },
      ),
    );
  }

  Widget _buildConsent(PublicValidationRequest request) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 72,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Iniciar validação',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                HomeScreen(requestToken: request.id),
                          ),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Validar Transferência'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnavailableState extends StatelessWidget {
  const _UnavailableState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
