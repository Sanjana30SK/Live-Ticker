import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DEX Display',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const DisplayScreen(),
    );
  }
}

class DisplayScreen extends StatefulWidget {
  const DisplayScreen({super.key});

  @override
  State<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends State<DisplayScreen>
    with SingleTickerProviderStateMixin {
  WebSocketChannel? _channel;
  bool _isConnected = false;
  String? _currentImage;
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  // Server runs on same PC so we use localhost
  final String _serverUrl = 'ws://localhost:8080';

  final Map<String, String> _imageMap = {
    'BUTTON_1': 'assets/images/image1.png',
    'BUTTON_2': 'assets/images/image2.png',
    'BUTTON_3': 'assets/images/image3.png',
    'BUTTON_4': 'assets/images/image4.png',
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _connectToServer();
  }

  void _connectToServer() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      setState(() => _isConnected = true);

      _channel!.stream.listen(
        (message) {
          final msg = message.toString();
          if (_imageMap.containsKey(msg)) {
            _animController.reset();
            setState(() => _currentImage = _imageMap[msg]);
            _animController.forward();
          }
        },
        onError: (error) {
          setState(() => _isConnected = false);
          Future.delayed(const Duration(seconds: 3), _connectToServer);
        },
        onDone: () {
          setState(() => _isConnected = false);
          Future.delayed(const Duration(seconds: 3), _connectToServer);
        },
      );
    } catch (e) {
      setState(() => _isConnected = false);
      Future.delayed(const Duration(seconds: 3), _connectToServer);
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Main image display
          _currentImage == null
              ? _buildWaitingScreen()
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox.expand(
                    child: Image.asset(_currentImage!, fit: BoxFit.contain),
                  ),
                ),

          // Connection status dot - top left
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isConnected ? Colors.greenAccent : Colors.redAccent,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _isConnected
                          ? Colors.greenAccent
                          : Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isConnected ? 'Connected' : 'Waiting for server...',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // Clear button - top right
          if (_currentImage != null)
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () => setState(() => _currentImage = null),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWaitingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.desktop_windows_outlined,
            size: 90,
            color: Colors.white.withOpacity(0.12),
          ),
          const SizedBox(height: 24),
          Text(
            'DEX Display Ready',
            style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 28,
              fontWeight: FontWeight.w300,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Press a button on the Android app',
            style: TextStyle(
              color: Colors.white.withOpacity(0.18),
              fontSize: 15,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
