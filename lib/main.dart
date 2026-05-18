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
      title: 'DEX Controller',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
      ),
      home: const ControllerScreen(),
    );
  }
}

class ControllerScreen extends StatefulWidget {
  const ControllerScreen({super.key});

  @override
  State<ControllerScreen> createState() => _ControllerScreenState();
}

class _ControllerScreenState extends State<ControllerScreen> {
  WebSocketChannel? _channel;
  bool _isConnected = false;
  String _statusMessage = 'Connecting...';
  int? _activeButton;

  // Your PC's IP address - already set!
  final String _serverUrl = 'ws://192.168.31.157:8080';

  @override
  void initState() {
    super.initState();
    _connectToServer();
  }

  void _connectToServer() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      setState(() {
        _isConnected = true;
        _statusMessage = 'Connected to Windows PC ✓';
      });

      _channel!.stream.listen(
        (message) {},
        onError: (error) {
          setState(() {
            _isConnected = false;
            _statusMessage = 'Reconnecting...';
          });
          Future.delayed(const Duration(seconds: 3), _connectToServer);
        },
        onDone: () {
          setState(() {
            _isConnected = false;
            _statusMessage = 'Reconnecting...';
          });
          Future.delayed(const Duration(seconds: 3), _connectToServer);
        },
      );
    } catch (e) {
      setState(() {
        _isConnected = false;
        _statusMessage = 'Cannot connect. Is server running?';
      });
      Future.delayed(const Duration(seconds: 3), _connectToServer);
    }
  }

  void _sendSignal(int buttonNumber) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add('BUTTON_$buttonNumber');
      setState(() => _activeButton = buttonNumber);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Showing Image $buttonNumber on PC 🖥️'),
          duration: const Duration(milliseconds: 1000),
          backgroundColor: const Color(0xFF6C63FF),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not connected! Start the server on your PC.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }

  Widget _buildButton({
    required int number,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    final isActive = _activeButton == number;
    return GestureDetector(
      onTap: () => _sendSignal(number),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isActive ? color : color.withOpacity(0.85),
          borderRadius: BorderRadius.circular(24),
          border: isActive ? Border.all(color: Colors.white, width: 3) : null,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(isActive ? 0.6 : 0.3),
              blurRadius: isActive ? 20 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 52),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isActive ? '● Active' : 'Tap to show',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        title: const Text(
          'DEX Remote Controller',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
              border: Border(
                bottom: BorderSide(
                  color: _isConnected
                      ? Colors.green.shade200
                      : Colors.red.shade200,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color: _isConnected ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _statusMessage,
                  style: TextStyle(
                    color: _isConnected
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Select an image to display\non the Windows screen',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.5),
          ),

          const SizedBox(height: 24),

          // 4 Buttons
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildButton(
                    number: 1,
                    label: 'Image 1',
                    color: const Color(0xFF6C63FF),
                    icon: Icons.filter_1_rounded,
                  ),
                  _buildButton(
                    number: 2,
                    label: 'Image 2',
                    color: const Color(0xFFFF6584),
                    icon: Icons.filter_2_rounded,
                  ),
                  _buildButton(
                    number: 3,
                    label: 'Image 3',
                    color: const Color(0xFF43D9AD),
                    icon: Icons.filter_3_rounded,
                  ),
                  _buildButton(
                    number: 4,
                    label: 'Image 4',
                    color: const Color(0xFFFFB347),
                    icon: Icons.filter_4_rounded,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: TextButton.icon(
              onPressed: _connectToServer,
              icon: const Icon(Icons.refresh, color: Color(0xFF6C63FF)),
              label: const Text(
                'Reconnect',
                style: TextStyle(color: Color(0xFF6C63FF)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
