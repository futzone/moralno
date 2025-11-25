import 'package:flutter/material.dart';
import '../network/websocket_client.dart';
import '../network/network_utils.dart';
import 'game_wrapper.dart';

class JoinGameScreen extends StatefulWidget {
  const JoinGameScreen({super.key});

  @override
  State<JoinGameScreen> createState() => _JoinGameScreenState();
}

class _JoinGameScreenState extends State<JoinGameScreen> {
  final TextEditingController _ipController = TextEditingController();
  bool _isConnecting = false;
  String? _errorMessage;

  Future<void> _connectToServer() async {
    final ip = _ipController.text.trim();

    if (ip.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter an IP address';
      });
      return;
    }

    if (!NetworkUtils.isValidIpAddress(ip)) {
      setState(() {
        _errorMessage = 'Invalid IP address format';
      });
      return;
    }

    setState(() {
      _isConnecting = true;
      _errorMessage = null;
    });

    try {
      final client = WebSocketClient();
      final connected = await client.connect(ip);

      if (!mounted) return;

      if (connected) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => GameWrapper(
              gameMode: GameMode.multiplayerClient,
              client: client,
            ),
          ),
        );
      } else {
        setState(() {
          _errorMessage = 'Invalid address or game not found';
          _isConnecting = false;
        });

        // Show toast message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid address or game not found'),
              backgroundColor: Colors.redAccent,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Invalid address or game not found';
        _isConnecting = false;
      });

      // Show toast message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid address or game not found'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Back Button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00d4ff).withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF00d4ff).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.group_add_rounded,
                            size: 64,
                            color: Color(0xFF00d4ff),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Title
                        const Text(
                          'JOIN GAME',
                          style: TextStyle(
                            fontFamily: 'Quantico',
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Enter the host\'s IP address',
                          style: TextStyle(
                            fontFamily: 'Quantico-Regular',
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 48),

                        // IP Input
                        Container(
                          constraints: const BoxConstraints(maxWidth: 400),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF00d4ff).withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: TextField(
                            controller: _ipController,
                            style: const TextStyle(
                              fontFamily: 'Quantico-Regular',
                              fontSize: 20,
                              color: Colors.white,
                            ),
                            decoration: const InputDecoration(
                              hintText: '192.168.1.100',
                              hintStyle: TextStyle(
                                color: Colors.white38,
                                fontFamily: 'Quantico-Regular',
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 20,
                              ),
                            ),
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            onSubmitted: (_) => _connectToServer(),
                          ),
                        ),

                        if (_errorMessage != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontFamily: 'Quantico-Regular',
                              fontSize: 14,
                            ),
                          ),
                        ],

                        const SizedBox(height: 40),

                        // Connect Button
                        SizedBox(
                          width: 200,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isConnecting ? null : _connectToServer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00d4ff),
                              foregroundColor: const Color(0xFF0f3460),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 8,
                              shadowColor: const Color(
                                0xFF00d4ff,
                              ).withOpacity(0.5),
                            ),
                            child: _isConnecting
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF0f3460),
                                      ),
                                    ),
                                  )
                                : const Text(
                                    'CONNECT',
                                    style: TextStyle(
                                      fontFamily: 'Quantico',
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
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
