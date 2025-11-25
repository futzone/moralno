import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/game_message.dart';

class WebSocketClient {
  WebSocketChannel? _channel;
  final StreamController<GameMessage> _messageController =
      StreamController.broadcast();
  bool _isConnected = false;
  String? _playerId;

  Stream<GameMessage> get messages => _messageController.stream;
  bool get isConnected => _isConnected;
  String? get playerId => _playerId;

  Future<bool> connect(String serverIp, {int port = 8080}) async {
    if (_isConnected) {
      print('Already connected');
      return true;
    }

    try {
      final uri = Uri.parse('ws://$serverIp:$port');
      _channel = WebSocketChannel.connect(uri);

      // Listen to server messages
      _channel!.stream.listen(
        (message) {
          try {
            final gameMsg = GameMessage.fromJsonString(message as String);

            // Store player ID from welcome message
            if (gameMsg.type == MessageType.playerJoin && _playerId == null) {
              _playerId = gameMsg.playerId;
            }

            _messageController.add(gameMsg);
          } catch (e) {
            print('Error parsing message: $e');
          }
        },
        onDone: () {
          print('Disconnected from server');
          _isConnected = false;
          _playerId = null;
        },
        onError: (error) {
          print('Connection error: $error');
          _isConnected = false;
          _playerId = null;
        },
      );

      _isConnected = true;
      print('Connected to server at $serverIp:$port');
      return true;
    } catch (e) {
      print('Failed to connect: $e');
      _isConnected = false;
      return false;
    }
  }

  void send(GameMessage message) {
    if (!_isConnected || _channel == null) {
      print('Not connected to server');
      return;
    }

    try {
      _channel!.sink.add(message.toJsonString());
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  Future<void> disconnect() async {
    if (!_isConnected) return;

    await _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    _playerId = null;

    print('Disconnected from server');
  }

  void dispose() {
    disconnect();
    _messageController.close();
  }
}
