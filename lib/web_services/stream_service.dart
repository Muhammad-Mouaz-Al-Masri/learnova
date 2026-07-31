import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

abstract class StreamService {
  void connect();
}

class WebSocketService implements StreamService {
  WebSocketService({required this.wsURL});
  String wsURL;
  WebSocketChannel? channel;
  @override
  void connect() {
    if (channel != null) return;
    channel = WebSocketChannel.connect(Uri.parse(wsURL));
    channel?.stream.listen((event) => event1, onError: error, onDone: done);
  }

  void event1(dynamic event) {
    if (event is! String) {
      return;
    }
    var value = jsonDecode(event);
    if (value["ping"] != null) sendPong();
  }

  void error() {
    print("error happend");
  }

  void done() {
    print('Connection disconneced');
  }

  void sendPong() {
    channel!.sink.add(jsonEncode({"Pong": DateTime.now().microsecond}));
  }
}
