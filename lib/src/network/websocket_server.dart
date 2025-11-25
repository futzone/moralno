import 'dart:async';
import 'dart:io';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/game_message.dart';

class WebSocketServer {
  HttpServer? _server;
  final Map<String, WebSocketChannel> _clients = {};
  final StreamController<GameMessage> _messageController =
      StreamController.broadcast();
  final int port;
  bool _isRunning = false;

  Stream<GameMessage> get messages => _messageController.stream;
  bool get isRunning => _isRunning;
  int get clientCount => _clients.length;

  WebSocketServer({this.port = 8080});

  Future<void> start() async {
    if (_isRunning) {
      print('Server already running');
      return;
    }

    final handler = webSocketHandler((WebSocketChannel webSocket) {
      final clientId = DateTime.now().millisecondsSinceEpoch.toString();
      _clients[clientId] = webSocket;
      print('Client connected: $clientId (Total: ${_clients.length})');

      // Send welcome message
      final welcomeMsg = GameMessage(
        type: MessageType.playerJoin,
        playerId: clientId,
        data: {'message': 'Connected to server'},
      );
      webSocket.sink.add(welcomeMsg.toJsonString());

      // Listen to client messages
      webSocket.stream.listen(
        (message) {
          try {
            final gameMsg = GameMessage.fromJsonString(message as String);
            _messageController.add(gameMsg);

            // Broadcast to all other clients
            _broadcast(gameMsg, excludeId: clientId);
          } catch (e) {
            print('Error parsing message: $e');
          }
        },
        onDone: () {
          print('Client disconnected: $clientId');
          _clients.remove(clientId);

          // Notify other clients
          final leaveMsg = GameMessage(
            type: MessageType.playerLeave,
            playerId: clientId,
            data: {},
          );
          _broadcast(leaveMsg);
        },
        onError: (error) {
          print('Client error: $error');
          _clients.remove(clientId);
        },
      );
    });

    try {
      _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
      _isRunning = true;
      print('WebSocket server started on port $port');
    } catch (e) {
      print('Failed to start server: $e');
      rethrow;
    }
  }

  void _broadcast(GameMessage message, {String? excludeId}) {
    final jsonString = message.toJsonString();
    for (final entry in _clients.entries) {
      if (entry.key != excludeId) {
        try {
          entry.value.sink.add(jsonString);
        } catch (e) {
          print('Error broadcasting to ${entry.key}: $e');
        }
      }
    }
  }

  void sendToClient(String clientId, GameMessage message) {
    final client = _clients[clientId];
    if (client != null) {
      try {
        client.sink.add(message.toJsonString());
      } catch (e) {
        print('Error sending to client $clientId: $e');
      }
    }
  }

  void broadcastToAll(GameMessage message) {
    _broadcast(message);
  }

  Future<void> stop() async {
    if (!_isRunning) return;

    // Close all client connections
    for (final client in _clients.values) {
      await client.sink.close();
    }
    _clients.clear();

    // Close server
    await _server?.close(force: true);
    _server = null;
    _isRunning = false;

    print('WebSocket server stopped');
  }

  void dispose() {
    stop();
    _messageController.close();
  }
}
