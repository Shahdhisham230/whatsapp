import 'package:flutter/material.dart';

void main() => runApp(const ChatApp());

// ---------------- Assets paths ----------------
// غيّري الأسماء هنا لو أسماء صورك مختلفة (الاسم والامتداد لازم يطابقوا بالظبط)
class AppAssets {
  static const logo = 'assets/images/logo.png';
  static const avatar = 'assets/images/avatar.png';
  static const background = 'assets/images/bg.png';
}

// ---------------- Colors ----------------
class AppColors {
  static const green = Color(0xFF188C4A);
  static const background = Color(0xFF1A1A1A);
  static const sentBubble = Color(0xFF232F3A);
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat UI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const ChatScreen(),
    );
  }
}

// ---------------- Model ----------------
enum MessageType { text, image }

class Message {
  final String? text;
  final String? imagePath;
  final bool isMe;
  final MessageType type;

  const Message.text(this.text, {required this.isMe})
      : type = MessageType.text,
        imagePath = null;

  const Message.image(this.imagePath, {required this.isMe})
      : type = MessageType.image,
        text = null;
}

// ---------------- Screen ----------------
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Message> _messages = [
    const Message.text('Hello !', isMe: false),
    const Message.text('Hello !', isMe: true),
    const Message.text(
      'Hey! Have you ever thought about how random moments can sometimes turn into the best memories? It’s like the universe loves to surprise us when we least expect it!',
      isMe: false,
    ),
    const Message.image(AppAssets.logo, isMe: false),
    const Message.text('what a Great Content Tp learn Flutter', isMe: true),
  ];

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _messages.add(Message.text(text, isMe: true)));
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ChatAppBar(),
      body: Stack(
        children: [
          // الخلفية (لو الصورة مش موجودة بيفضل اللون الغامق)
          Positioned.fill(
            child: Image.asset(
              AppAssets.background,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('BACKGROUND ERROR: $error');
                return const SizedBox.shrink();
              },
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  itemCount: _messages.length,
                  itemBuilder: (_, i) => MessageBubble(message: _messages[i]),
                ),
              ),
              ChatInputBar(controller: _controller, onSend: _send),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- AppBar ----------------
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.green,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () {},
      ),
      title: Row(
        children: [
          ClipOval(
            child: Image.asset(
              AppAssets.avatar,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('AVATAR ERROR: $error');
                return Container(
                  width: 48,
                  height: 48,
                  color: Colors.white24,
                  child: const Icon(Icons.person, color: Colors.white70),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'John Safwat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.call_outlined),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam_outlined, size: 28),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ---------------- Message Bubble ----------------
class MessageBubble extends StatelessWidget {
  final Message message;
  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final maxWidth = MediaQuery.of(context).size.width * 0.72;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: message.type == MessageType.image
            ? const EdgeInsets.all(12)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isMe ? AppColors.sentBubble : AppColors.green,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 6),
            bottomRight: Radius.circular(isMe ? 6 : 18),
          ),
        ),
        child: message.type == MessageType.text
            ? Text(
                message.text!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.3,
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  color: Colors.white,
                  height: 125,
                  width: double.infinity,
                  child: Image.asset(
                    message.imagePath!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      debugPrint('LOGO ERROR: $error');
                      return const Center(
                        child: Icon(Icons.image, size: 48, color: Colors.grey),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------------- Input Bar ----------------
class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.green, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.camera_alt_outlined,
                        color: Colors.white, size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: AppColors.green,
                        onSubmitted: (_) => onSend(),
                        decoration: const InputDecoration(
                          hintText: 'Type a Message ...',
                          hintStyle: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onSend,
                      child: Transform.rotate(
                        angle: -0.4,
                        child: const Icon(Icons.send_outlined,
                            color: Colors.white, size: 24),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 56,
              width: 56,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_none_rounded,
                  color: Colors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}