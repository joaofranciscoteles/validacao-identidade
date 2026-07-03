import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';
import '../services/public_validation_service.dart';
import 'camera_validation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.requestToken});

  final String requestToken;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService locationService = LocationService();
  final PublicValidationService validationService = PublicValidationService();

  bool carregando = false;
  Position? localizacao;
  String? mensagemErro;

  Future<void> iniciarValidacao() async {
    setState(() {
      carregando = true;
      mensagemErro = null;
    });

    try {
      Position posicao = await locationService.obterLocalizacaoAtual();
      await validationService.submitLocation(
        token: widget.requestToken,
        position: posicao,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CameraValidationScreen(
            requestToken: widget.requestToken,
            latitude: posicao.latitude,
            longitude: posicao.longitude,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        mensagemErro = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Validação de Identidade'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified_user, size: 80, color: Colors.blue),
                  const SizedBox(height: 16),
                  const Text(
                    'Validação de Transferência necessária',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Após a autorização, a transferência será realizada'
                    'para sua conta!'
                    
                    ,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  if (carregando)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton.icon(
                      onPressed: iniciarValidacao,
                      icon: const Icon(Icons.location_on),
                      label: const Text('Iniciar validação'),
                    ),

                  if (mensagemErro != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      mensagemErro!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  if (localizacao != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Localização obtida com sucesso!',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Latitude: ${localizacao!.latitude}'),
                    Text('Longitude: ${localizacao!.longitude}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
