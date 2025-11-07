import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR & Barcode Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),
      home: ScannerPage(),
    );
  }
}

class ScannerPage extends StatefulWidget {
  @override
  _ScannerPageState createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  String? _codigoDetectado;
  bool _isDialogShown = false;
  final MobileScannerController _controller = MobileScannerController();

  void _mostrarResultado(String code) {
    if (!_isDialogShown) {
      _isDialogShown = true;
      final Uri? uri = Uri.tryParse(code);
      final bool isUrl = uri != null && (uri.scheme == 'http' || uri.scheme == 'https');

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('✅ Código Detectado'),
          content: isUrl
              ? InkWell(
                  child: Text(
                    code,
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color.fromARGB(255, 120, 176, 221),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  onTap: () async {
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('No se pudo abrir el enlace')),
                      );
                    }
                    Navigator.pop(context);
                    _isDialogShown = false;
                  },
                )
              : Text(code, style: TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              child: Text('Cerrar'),
              onPressed: () {
                Navigator.pop(context);
                _isDialogShown = false;
              },
            )
          ],
        ),
      );
    }
  }

  void _reiniciarEscaneo() {
    setState(() {
      _codigoDetectado = null;
    });
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color.fromARGB(255, 137, 119, 191), Colors.deepPurple.shade200],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: (BarcodeCapture capture) {
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;
                  if (code != null && _codigoDetectado != code) {
                    setState(() {
                      _codigoDetectado = code;
                    });
                    _mostrarResultado(code);
                    break;
                  }
                }
              },
            ),
            Center(
              child: Icon(
                Icons.qr_code_scanner,
                size: 100,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            if (_codigoDetectado != null)
              Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: Card(
                  elevation: 8,
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Código detectado:\n$_codigoDetectado',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _reiniciarEscaneo,
        backgroundColor: const Color.fromARGB(255, 138, 107, 190),
        child: Icon(Icons.refresh),
        tooltip: 'Reiniciar escaneo',
      ),
    );
  }
}
