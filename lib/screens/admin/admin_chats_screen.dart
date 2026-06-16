import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../services/chat_service.dart';
import '../chat/chat_screen.dart';

class AdminChatsScreen extends StatelessWidget {
  const AdminChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
    final chatService = ChatService();

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color),
        title: Text(
          'Messages',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.w700,
            fontSize: 24,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: chatService.getUserChats(userId, isAdmin: true),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error loading chats: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = snapshot.data!.docs;

          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.mark_chat_unread_rounded, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Inbox is empty', style: TextStyle(fontSize: 18, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('When users send support queries,\nthey will appear here instantly.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade400)),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: chats.length,
            separatorBuilder: (context, index) => Divider(height: 1, indent: 80, endIndent: 16, color: Colors.grey.withOpacity(0.15)),
            itemBuilder: (context, index) {
              final chatData = chats[index].data() as Map<String, dynamic>;
              final participants = List<String>.from(chatData['participants'] ?? []);
              
              final otherUserId = participants.firstWhere(
                (id) => id != userId, 
                orElse: () => 'Unknown User'
              );
              
              final lastMessage = chatData['lastMessage'] ?? '';
              
              final timestamp = chatData['updatedAt'] as Timestamp?;
              final timeString = timestamp != null 
                  ? _formatTime(timestamp.toDate()) 
                  : 'Just now';

              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        adminId: otherUserId,
                        productId: chatData['productId'],
                        existingChatId: chats[index].id,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      // VIBRANT PROFILE AVATAR
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _getAvatarGradient(otherUserId),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _getAvatarGradient(otherUserId)[0].withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            otherUserId.substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // CHAT DETAILS
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: FutureBuilder<DocumentSnapshot>(
                                    future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                                    builder: (context, userSnapshot) {
                                      String displayName = 'Loading...';
                                      if (userSnapshot.connectionState == ConnectionState.done) {
                                        if (userSnapshot.hasData && userSnapshot.data!.exists) {
                                          final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                                          final name = userData['name']?.toString() ?? '';
                                          final email = userData['email']?.toString() ?? '';
                                          displayName = name.isNotEmpty ? name : (email.isNotEmpty ? email : otherUserId);
                                        } else {
                                          displayName = 'User: $otherUserId';
                                        }
                                      }
                                      return Text(
                                        displayName,
                                        maxLines: 1, 
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                      );
                                    },
                                  ),
                                ),
                                Text(
                                  timeString,
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lastMessage.isEmpty ? 'Tap to start chat' : lastMessage, 
                                    maxLines: 1, 
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: lastMessage.isEmpty ? Colors.blueAccent : Colors.grey.shade600, fontSize: 14),
                                  ),
                                ),
                                if (chatData['productId'] != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text('Product', style: TextStyle(fontSize: 10, color: Colors.orange.shade800, fontWeight: FontWeight.bold)),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text('Support', style: TextStyle(fontSize: 10, color: Colors.green.shade800, fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Generates a consistent colorful gradient depending on the User's ID
  List<Color> _getAvatarGradient(String id) {
    int hash = id.hashCode.abs();
    List<List<Color>> gradients = [
      [const Color(0xFFFF512F), const Color(0xFFDD2476)], // Vibrant Red/Pink
      [const Color(0xFF4776E6), const Color(0xFF8E54E9)], // Deep Blue/Purple
      [const Color(0xFF00B4DB), const Color(0xFF0083B0)], // Aqua Marine
      [const Color(0xFF1D976C), const Color(0xFF93F9B9)], // Fresh Green
      [const Color(0xFFF2994A), const Color(0xFFF2C94C)], // Sunset Orange
    ];
    return gradients[hash % gradients.length];
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final isToday = now.day == date.day && now.month == date.month && now.year == date.year;
    
    if (isToday) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}
