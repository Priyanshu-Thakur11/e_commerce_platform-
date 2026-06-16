import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String adminId;
  final String? productId;
  final String? existingChatId;
  final double? bottomPadding;

  const ChatScreen({
    super.key, 
    required this.adminId, 
    this.productId, 
    this.existingChatId,
    this.bottomPadding,
  });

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
      try {
        final chatId = widget.existingChatId ?? 
            await _chatService.createOrGetChat(userId, widget.adminId, productId: widget.productId);

        if (!mounted) return;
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
              if (!mounted) return;
              setState(() {
                _productName = data['name'] ?? '';
                _productImage = data['imageUrl'] ?? '';
              });
            }
          } catch (_) {}
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load chat: $e')));
        }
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

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context).user?.uid;
    final isProductChat = widget.productId != null && widget.productId!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              isProductChat ? 'Product Support' : 'Customer Support',
              style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (_productName != null && _productName!.isNotEmpty)
              Text(
                _productName!,
                style: const TextStyle(color: Colors.black45, fontSize: 12, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          if (_productImage != null && _productImage!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 4, bottom: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _productImage!, 
                  width: 40, 
                  height: 40, 
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _chatId == null
                      ? const Center(child: Text('Unable to start chat', style: TextStyle(color: Colors.grey)))
                      : StreamBuilder<QuerySnapshot>(
                          stream: _chatService.getMessages(_chatId!),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Center(child: Text('Error: ${snapshot.error}'));
                            }
                            if (!snapshot.hasData) {
                              return const Center(child: CircularProgressIndicator());
                            }

                            final messages = snapshot.data!.docs;

                            if (messages.isEmpty) {
                              return const Center(
                                child: Text("Say hi! 👋", style: TextStyle(fontSize: 18, color: Colors.black45, fontWeight: FontWeight.w500)),
                              );
                            }

                            return ListView.builder(
                              reverse: true,
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index].data() as Map<String, dynamic>;

                                final isMe = message['senderId'] == userId;
                                final text = message['message'] ?? '';
                                final type = message['type'] ?? 'text';
                                final imageUrl = message['imageUrl'] ?? '';
                                Timestamp? ts = message['createdAt'];
                                final timeStr = ts != null 
                                    ? "${ts.toDate().hour.toString().padLeft(2, '0')}:${ts.toDate().minute.toString().padLeft(2, '0')}" 
                                    : "";

                                Widget bubbleChild;

                                if (type == 'image' && imageUrl.isNotEmpty) {
                                  bubbleChild = ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.network(imageUrl, width: 220, height: 220, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                                  );
                                } else {
                                  bubbleChild = Text(
                                    text, 
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.black87,
                                      fontSize: 15,
                                      height: 1.3,
                                    ),
                                  );
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (!isMe)
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: Colors.black12,
                                          child: Icon(Icons.person, size: 16, color: Colors.black45),
                                        ),
                                      if (!isMe) const SizedBox(width: 8),
                                      
                                      Flexible( // Wrap container in Flexible
                                        child: Container(
                                          padding: type == 'image' ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          decoration: BoxDecoration(
                                            color: isMe ? const Color(0xFF007AFF) : Colors.white,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.04),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              )
                                            ],
                                            borderRadius: BorderRadius.only(
                                              topLeft: const Radius.circular(20),
                                              topRight: const Radius.circular(20),
                                              bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                                              bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                            children: [
                                              bubbleChild,
                                              if (type != 'image' && timeStr.isNotEmpty)
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 4),
                                                  child: Text(
                                                    timeStr,
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: isMe ? Colors.white70 : Colors.black38,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                )
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),

                SafeArea(
                  child: Container(
                    margin: EdgeInsets.only(left: 16, right: 16, bottom: widget.bottomPadding ?? 16, top: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SizedBox(width: 6),
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt, color: Colors.black54, size: 20),
                          ),
                          onPressed: (_chatId == null || userId == null)
                              ? null
                              : () async {
                                  try {
                                    final ImagePicker picker = ImagePicker();
                                    final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                                    if (file == null) return;
  
                                    final downloadUrl = await _chatService.uploadChatImage(file.path, _chatId!);
                                    await _chatService.sendMessage(chatId: _chatId!, senderId: userId, imageUrl: downloadUrl, type: 'image');
                                  } catch (e) {
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Image upload failed')));
                                  }
                                },
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            minLines: 1,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Type a message...',
                              hintStyle: TextStyle(color: Colors.black38),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6, right: 6),
                          child: Material(
                            color: const Color(0xFF007AFF),
                            borderRadius: BorderRadius.circular(24),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () async {
                                final text = _messageController.text.trim();
                                if (text.isEmpty || _chatId == null || userId == null) return;
                                
                                _messageController.clear();
                                try {
                                  await _chatService.sendMessage(chatId: _chatId!, senderId: userId, message: text);
                                } catch (e) {
                                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Send failed: $e')));
                                }
                              },
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ),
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
