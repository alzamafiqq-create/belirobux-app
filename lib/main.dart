cat > lib/main.dart <<'EOF'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const BeliRobuxApp());
}

class BeliRobuxApp extends StatelessWidget {
  const BeliRobuxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BELIROBUX',
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final WebViewController controller;

  int progress = 0;
  bool loading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFFFFF))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (!mounted) return;
            setState(() {
              progress = value;
            });
          },
          onPageStarted: (url) {
            if (!mounted) return;
            setState(() {
              loading = true;
              hasError = false;
            });
          },
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() {
              loading = false;
              hasError = false;
              progress = 100;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == false) return;
            if (!mounted) return;

            setState(() {
              loading = false;
              hasError = true;
            });
          },
        ),
      )
      ..loadRequest(
        Uri.parse('https://belirobuxinstan.my.id'),
      );
  }

  Future<void> goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else {
      SystemNavigator.pop();
    }
  }

  Future<void> reloadPage() async {
    setState(() {
      loading = true;
      hasError = false;
      progress = 0;
    });
    await controller.reload();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) goBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              if (!hasError)
                WebViewWidget(controller: controller),

              if (loading && !hasError)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    value: progress == 100
                        ? null
                        : progress / 100,
                    minHeight: 3,
                    backgroundColor: Colors.white,
                    color: const Color(0xFF0755D8),
                  ),
                ),

              if (hasError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 65,
                          color: Color(0xFF0755D8),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Koneksi Bermasalah',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tidak dapat membuka BELIROBUX. '
                          'Periksa koneksi internet kamu.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton.icon(
                          onPressed: reloadPage,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF0755D8),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
EOF
