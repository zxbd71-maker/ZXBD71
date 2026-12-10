import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const ShieldApp());

class ShieldApp extends StatelessWidget {
  const ShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZXBD22 SHIELD AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38D6A3),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}

class ChatMessage {
  ChatMessage(this.text, this.fromUser);
  final String text;
  final bool fromUser;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _tts = FlutterTts();
  final _speech = stt.SpeechToText();
  final List<ChatMessage> _messages = [
    ChatMessage(
      'স্বাগতম! আমি ZXBD22 SHIELD AI-এর প্রাথমিক ডেমো। '
      'এখন আমি সাধারণ ডেমো উত্তর দিতে পারি।',
      false,
    ),
  ];
  bool _listening = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _messages.add(ChatMessage(text, true));
      _controller.clear();
      _busy = true;
    });
    _jumpToBottom();

    // Free offline-style demo reply. Connect a protected AI backend later
    // for genuine open-ended AI answers; never put a secret API key in the app.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final lower = text.toLowerCase();
    String reply;
    if (lower.contains('hello') || lower.contains('হ্যালো') || lower.contains('hi')) {
      reply = 'হ্যালো! 😊 কী নিয়ে কথা বলতে চাও?';
    } else if (lower.contains('তোমার নাম') || lower.contains('your name')) {
      reply = 'আমার নাম ZXBD22 SHIELD AI।';
    } else if (lower.contains('কেমন আছ') || lower.contains('how are you')) {
      reply = 'আমি ভালো আছি! তোমার দিন কেমন যাচ্ছে?';
    } else {
      reply = 'তোমার কথাটি বুঝেছি: “$text”। '
          'এটি এখন একটি প্রাথমিক ডেমো; আসল AI উত্তর পেতে পরে নিরাপদ AI সার্ভার যুক্ত করতে হবে।';
    }

    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(reply, false));
      _busy = false;
    });
    _jumpToBottom();
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!available) {
      _showMessage('এই ডিভাইসে Speech Recognition চালু করা যায়নি।');
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'bn_BD',
      onResult: (result) {
        setState(() => _controller.text = result.recognizedWords);
      },
    );
  }

  Future<void> _speak(String text) async {
    await _tts.setLanguage('bn-BD');
    await _tts.speak(text);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ZXBD22 SHIELD AI', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Personal AI • Demo v1.0', style: TextStyle(fontSize: 11, color: Colors.white60)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'About',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'ZXBD22 SHIELD AI',
              applicationVersion: '1.0 Demo',
              children: const [
                Text('Personal-use prototype. No camera, account system, or cloud AI is connected yet.'),
              ],
            ),
            icon: const Icon(Icons.shield_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_busy ? 1 : 0),
              itemBuilder: (context, index) {
                if (_busy && index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('ZXBD22 উত্তর তৈরি করছে…', style: TextStyle(color: Colors.white60)),
                    ),
                  );
                }
                final message = _messages[index];
                return Align(
                  alignment: message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: message.fromUser
                          ? const Color(0xFF145B50)
                          : const Color(0xFF1B293B),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(message.text, style: const TextStyle(fontSize: 15, height: 1.4)),
                        ),
                        if (!message.fromUser)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Read aloud',
                            onPressed: () => _speak(message.text),
                            icon: const Icon(Icons.volume_up_outlined, size: 19),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _toggleMic,
                    tooltip: _listening ? 'Stop listening' : 'Speak',
                    icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'ZXBD22-কে মেসেজ লেখো…',
                        filled: true,
                        fillColor: const Color(0xFF172235),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
