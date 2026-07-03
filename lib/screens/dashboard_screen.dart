import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/validation_request.dart';
import '../services/auth_service.dart';
import '../services/validation_request_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ValidationRequestService _requestService = ValidationRequestService();
  bool _creating = false;

  Future<void> _createRequest() async {
    setState(() => _creating = true);

    try {
      await _requestService.create();
      if (mounted) {
        _showMessage('Link criado com validade de 7 dias.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Não foi possível criar o link. Verifique as regras do Firestore.',
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  Future<void> _copyLink(ValidationRequest request) async {
    await Clipboard.setData(ClipboardData(text: request.link));
    if (mounted) {
      _showMessage('Link copiado.');
    }
  }

  Future<void> _copyLocation(ValidationRequest request) async {
    await Clipboard.setData(
      ClipboardData(text: '${request.latitude}, ${request.longitude}'),
    );
    if (mounted) {
      _showMessage('Localização copiada.');
    }
  }

  Future<void> _revoke(ValidationRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revogar link?'),
        content: const Text(
          'Depois de revogado, este link não poderá mais ser utilizado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revogar'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _requestService.revoke(request.id);
      if (mounted) {
        _showMessage('Link revogado.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível revogar o link.', isError: true);
      }
    }
  }

  Future<void> _delete(ValidationRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir solicitação?'),
        content: Text(
          request.status == 'pending' && !request.isExpired
              ? 'O registro será excluído definitivamente e o link deixará '
                    'de funcionar.'
              : 'O registro será excluído definitivamente. Esta ação não '
                    'pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _requestService.delete(request.id);
      if (mounted) {
        _showMessage('Solicitação excluída.');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Não foi possível excluir a solicitação.', isError: true);
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.authService.currentUser?.email ?? 'Usuário';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas validações'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: widget.authService.sair,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _creating ? null : _createRequest,
        icon: _creating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_link),
        label: Text(_creating ? 'Criando...' : 'Criar link'),
      ),
      body: StreamBuilder<List<ValidationRequest>>(
        stream: _requestService.watchMine(),
        builder: (context, snapshot) {
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                sliver: SliverToBoxAdapter(child: _Header(email: email)),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorState(),
                )
              else if ((snapshot.data ?? []).isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList.separated(
                    itemCount: snapshot.data!.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final request = snapshot.data![index];
                      return _RequestCard(
                        request: request,
                        onCopy: () => _copyLink(request),
                        onCopyLocation: () => _copyLocation(request),
                        onRevoke: () => _revoke(request),
                        onDelete: () => _delete(request),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              child: Icon(Icons.verified_user_outlined, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Olá!', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(email, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  const Text(
                    'Crie um link e compartilhe com a pessoa que realizará a validação.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.onCopy,
    required this.onCopyLocation,
    required this.onRevoke,
    required this.onDelete,
  });

  final ValidationRequest request;
  final VoidCallback onCopy;
  final VoidCallback onCopyLocation;
  final VoidCallback onRevoke;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo(request);
    final canRevoke = request.status == 'pending' && !request.isExpired;
    final hasLocation = request.latitude != null && request.longitude != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Solicitação ${request.id.substring(0, 6).toUpperCase()}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  avatar: Icon(status.icon, size: 16, color: status.color),
                  label: Text(status.label),
                  side: BorderSide(color: status.color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Criado em ${_formatDate(request.createdAt)}'),
            Text('Válido até ${_formatDate(request.expiresAt)}'),
            if (request.completedAt != null)
              Text('Concluído em ${_formatDate(request.completedAt!)}'),
            if (hasLocation) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.green),
                        SizedBox(width: 6),
                        Text(
                          'Localização recebida',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      '${request.latitude!.toStringAsFixed(6)}, '
                      '${request.longitude!.toStringAsFixed(6)}',
                    ),
                    if (request.accuracy != null)
                      Text(
                        'Precisão aproximada: '
                        '${request.accuracy!.toStringAsFixed(1)} m',
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(request.link, maxLines: 2),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar link'),
                ),
                if (hasLocation)
                  TextButton.icon(
                    onPressed: onCopyLocation,
                    icon: const Icon(Icons.location_on),
                    label: const Text('Copiar localização'),
                  ),
                if (canRevoke)
                  TextButton.icon(
                    onPressed: onRevoke,
                    icon: const Icon(Icons.link_off),
                    label: const Text('Revogar'),
                  ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Excluir'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static _StatusInfo _statusInfo(ValidationRequest request) {
    if (request.isExpired) {
      return const _StatusInfo(
        label: 'Expirado',
        color: Colors.orange,
        icon: Icons.schedule,
      );
    }

    return switch (request.status) {
      'completed' => const _StatusInfo(
        label: 'Concluído',
        color: Colors.green,
        icon: Icons.check_circle,
      ),
      'revoked' => const _StatusInfo(
        label: 'Revogado',
        color: Colors.red,
        icon: Icons.block,
      ),
      _ => const _StatusInfo(
        label: 'Pendente',
        color: Colors.blue,
        icon: Icons.hourglass_top,
      ),
    };
  }

  static String _formatDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}

class _StatusInfo {
  const _StatusInfo({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.link_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Nenhuma solicitação criada.', textAlign: TextAlign.center),
            SizedBox(height: 8),
            Text(
              'Use o botão “Criar link” para começar.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Não foi possível acessar as solicitações.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Confira sua conexão e as regras do Firestore.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
