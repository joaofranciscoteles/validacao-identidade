import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../widgets/face_oval_painter.dart';
import 'success_screen.dart';

class CameraValidationScreen extends StatefulWidget {
  final String requestToken;
  final double latitude;
  final double longitude;

  const CameraValidationScreen({
    super.key,
    required this.requestToken,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<CameraValidationScreen> createState() => _CameraValidationScreenState();
}

class _CameraValidationScreenState extends State<CameraValidationScreen> {
  CameraController? cameraController;
  bool carregando = true;
  bool capturando = false;
  String? mensagemErro;

  @override
  void initState() {
    super.initState();
    iniciarCamera();
  }

  Future<void> capturarFoto() async {
    final controller = cameraController;
    if (controller == null || !controller.value.isInitialized || capturando) {
      return;
    }

    setState(() {
      capturando = true;
      mensagemErro = null;
    });

    try {
      final photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessScreen(
            requestToken: widget.requestToken,
            photoBytes: bytes,
            latitude: widget.latitude,
            longitude: widget.longitude,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          capturando = false;
          mensagemErro = 'Não foi possível capturar a foto: $error';
        });
      }
    }
  }

  Future<void> iniciarCamera() async {
    try {
      final cameras = await availableCameras();

      final cameraFrontal = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      cameraController = CameraController(
        cameraFrontal,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        carregando = false;
      });
    } catch (e) {
      setState(() {
        carregando = false;
        mensagemErro = 'Erro ao abrir câmera: $e';
      });
    }
  }

  @override
  void dispose() {
    cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (mensagemErro != null &&
        (cameraController == null || !cameraController!.value.isInitialized)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Validação facial')),
        body: Center(
          child: Text(
            mensagemErro!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: CameraPreview(cameraController!)),

          Positioned.fill(child: CustomPaint(painter: FaceOvalPainter())),

          Positioned(
            top: 60,
            left: 24,
            right: 24,
            child: Column(
              children: [
                const Text(
                  'Posicione seu rosto dentro do oval',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lat: ${widget.latitude}\nLong: ${widget.longitude}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          if (mensagemErro != null)
            Positioned(
              left: 24,
              right: 24,
              bottom: 112,
              child: Material(
                color: Colors.red.shade700,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    mensagemErro!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),

          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: capturando ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Voltar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: capturando ? null : capturarFoto,
                    icon: capturando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.camera_alt),
                    label: Text(capturando ? 'Capturando...' : 'Capturar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
