import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../network/websocket_server.dart';
import '../network/network_utils.dart';
import 'game_wrapper.dart';

class HostGameScreen extends StatefulWidget {
  const HostGameScreen({super.key});

  @override
  State<HostGameScreen> createState() => _HostGameScreenState();
}

class _HostGameScreenState extends State<HostGameScreen> {
  String? _ipAddress;
  bool _isLoading = true;
  bool _serverStarted = false;
  WebSocketServer? _server;

  @override
  void initState() {
    super.initState();
    _initializeServer();
  }

  Future<void> _initializeServer() async {
    final ip = await NetworkUtils.getLocalIpAddress();

    if (ip == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _ipAddress = ip;
      _isLoading = false;
    });
  }

  Future<void> _startServer() async {
    if (_ipAddress == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      _server = WebSocketServer(port: 8080);
      await _server!.start();

      if (!mounted) return;

      setState(() {
        _serverStarted = true;
        _isLoading = false;
      });

      // Navigate to game after a short delay
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              GameWrapper(gameMode: GameMode.multiplayerHost, server: _server),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to start server: $e')));
    }
  }

  void _copyIpAddress() {
    if (_ipAddress != null) {
      Clipboard.setData(ClipboardData(text: _ipAddress!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('IP address copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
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
                            Icons.wifi_tethering_rounded,
                            size: 64,
                            color: Color(0xFF00d4ff),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Title
                        const Text(
                          'HOST GAME',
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
                          'Share this IP with your friends',
                          style: TextStyle(
                            fontFamily: 'Quantico-Regular',
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 48),

                        // IP Display
                        if (_isLoading)
                          const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF00d4ff),
                            ),
                          )
                        else if (_ipAddress != null)
                          Container(
                            constraints: const BoxConstraints(maxWidth: 400),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF00d4ff).withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'YOUR IP ADDRESS',
                                  style: TextStyle(
                                    fontFamily: 'Quantico-Regular',
                                    fontSize: 12,
                                    color: Colors.white54,
                                    letterSpacing: 2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _ipAddress!,
                                      style: const TextStyle(
                                        fontFamily: 'Quantico',
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00d4ff),
                                        letterSpacing: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    IconButton(
                                      onPressed: _copyIpAddress,
                                      icon: const Icon(Icons.copy_rounded),
                                      color: const Color(0xFF00d4ff),
                                      tooltip: 'Copy IP',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )
                        else
                          const Text(
                            'Unable to get IP address.\nPlease check your network connection.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Quantico-Regular',
                              fontSize: 16,
                              color: Colors.redAccent,
                            ),
                          ),

                        const SizedBox(height: 40),

                        // Start Server Button
                        if (_ipAddress != null && !_serverStarted)
                          SizedBox(
                            width: 200,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _startServer,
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
                              child: const Text(
                                'START SERVER',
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
