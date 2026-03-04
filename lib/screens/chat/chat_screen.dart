import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String adminId;
  final String? productId;

  const ChatScreen({super.key, required this.adminId, this.productId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _chatId;
  bool _isLoading = true;
  String? _productName;
  String? _productImage;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;

    if (userId != null) {
      final chatId = await _chatService.createOrGetChat(userId, widget.adminId, productId: widget.productId);

      setState(() {
        _chatId = chatId;
        _isLoading = false;
      });

      // Mark messages read when opening the chat
      try {
        await _chatService.markMessagesRead(chatId, userId);
      } catch (_) {}

      // If this chat is about a product, fetch product preview
      if (widget.productId != null && widget.productId!.isNotEmpty) {
        try {
          final doc = await FirebaseFirestore.instance.collection('products').doc(widget.productId).get();
          if (doc.exists) {
            final data = doc.data()!;
            setState(() {
              _productName = data['name'] ?? '';
              _productImage = data['imageUrl'] ?? '';
            });
          }
        } catch (_) {}
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context).user?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Support Chat'),
            if (_productName != null && _productName!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(width: 1, height: 24, color: Colors.white24),
              const SizedBox(width: 8),
              if (_productImage != null && _productImage!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(_productImage!, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 20)),
                ),
              const SizedBox(width: 8),
              Expanded(child: Text(_productName ?? '', style: const TextStyle(fontSize: 14))),
            ],
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _chatId == null
                      ? const Center(child: Text('Unable to start chat'))
                      : StreamBuilder<QuerySnapshot>(
                          stream: _chatService.getMessages(_chatId!),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                            final messages = snapshot.data!.docs;

                            // schedule scroll to bottom when new data arrives
                            _scrollToBottom();

                            return ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index].data() as Map<String, dynamic>;

                                final isMe = message['senderId'] == userId;
                                final text = message['message'] ?? '';
                                final type = message['type'] ?? 'text';
                                final imageUrl = message['imageUrl'] ?? '';

                                Widget bubbleChild;

                                if (type == 'image' && imageUrl.isNotEmpty) {
                                  bubbleChild = ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(imageUrl, width: 200, height: 200, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                                  );
                                } else {
                                  bubbleChild = Text(text, style: TextStyle(color: isMe ? Colors.white : Colors.black87));
                                }

                                return Align(
                                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(vertical: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(color: isMe ? Theme.of(context).primaryColor : Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                                      child: bubbleChild,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
                  child: Row(
                    children: [
                      Expanded(child: TextField(controller: _messageController, decoration: const InputDecoration(hintText: 'Type a message...', border: InputBorder.none))),
                      IconButton(
                        icon: const Icon(Icons.photo_camera_outlined),
                        onPressed: (_chatId == null || userId == null)
                            ? null
                            : () async {
                                try {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                                  if (file == null) return;

                                  final downloadUrl = await _chatService.uploadChatImage(file.path, _chatId!);
                                  await _chatService.sendMessage(chatId: _chatId!, senderId: userId, imageUrl: downloadUrl, type: 'image');
                                  _scrollToBottom();
                                } catch (e) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Image send failed: $e')));
                                }
                              },
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () async {
                          final text = _messageController.text.trim();

                          if (text.isEmpty || _chatId == null || userId == null) return;

                          try {
                            await _chatService.sendMessage(chatId: _chatId!, senderId: userId, message: text);

                            _messageController.clear();

                            _scrollToBottom();
                          } catch (e) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Send failed: $e')));
                          }
                        },
                      )
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
