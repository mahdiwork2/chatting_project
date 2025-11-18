import 'dart:async';
import 'package:flutter/material.dart';
import 'package:signalr_netcore/signalr_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/UIUser.dart';
import '../../domain/usecases/get_users.dart';
import '../../domain/usecases/get_messages_between_users.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/send_brodcast_message.dart';
import 'user_details_page.dart';
import 'broadcast_page.dart';

class HomePage extends StatefulWidget {
  final User currentUser;
  final GetUsersUserCase getUsersUseCase;
  final GetMessagesBetweenUsersUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final SendBrodcastMessage sendBrodcastMessage;

  const HomePage({
    super.key,
    required this.currentUser,
    required this.getUsersUseCase,
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    required this.sendBrodcastMessage,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HubConnection hubConnection;
  List<UIUser> users = [];
  bool isLoading = true;

  /// Keep track of online user IDs received from SignalR snapshot
  Set<int> onlineSnapshot = {};

  @override
  void initState() {
    super.initState();
    _initSignalRThenLoadUsers();
  }

  // ----------------------------
  // Initialize SignalR first, then load users
  // ----------------------------
  Future<void> _initSignalRThenLoadUsers() async {
    await _initSignalR();
    await _loadUsers();
  }

  // ----------------------------
  // Load users from API and merge with onlineSnapshot
  // ----------------------------
  Future<void> _loadUsers() async {
    try {
      final allUsers = await widget.getUsersUseCase.getAllUsers();

      setState(() {
        users = allUsers
            .where((u) => u.id != widget.currentUser.id)
            .map(
              (apiUser) => UIUser(
                id: apiUser.id,
                username: apiUser.username,
                email: apiUser.email,
                // Merge API data with snapshot online status
                isOnline: onlineSnapshot.contains(apiUser.id),
              ),
            )
            .toList();

        users.sort((a, b) => a.username.compareTo(b.username));
        isLoading = false;
      });
    } catch (e) {
      debugPrint("❌ Error loading users: $e");
    }
  }

  // ----------------------------
  // Initialize SignalR
  // ----------------------------
  Future<void> _initSignalR() async {
    final url =
        "http://192.168.10.180:5001/chatHub?userId=${widget.currentUser.id}";

    hubConnection = HubConnectionBuilder()
        .withUrl(
          url,
          options: HttpConnectionOptions(
            transport: HttpTransportType.WebSockets,
          ),
        )
        .withAutomaticReconnect()
        .build();

    // ------------------------
    // 1️⃣ Listen for individual status changes
    // ------------------------
    hubConnection.on("UserStatusChanged", (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final int userId = arguments[0] as int;
      final bool isOnline = arguments[1] as bool;

      setState(() {
        final index = users.indexWhere((u) => u.id == userId);
        if (index != -1) {
          users[index].isOnline = isOnline;
        } else {
          // Add unknown user if not in list yet
          users.add(
            UIUser(
              id: userId,
              username: "Unknown",
              email: "",
              isOnline: isOnline,
            ),
          );
        }
      });
    });

    // ------------------------
    // 2️⃣ Listen for snapshot of online users
    // ------------------------
    hubConnection.on("UserStatusSnapshot", (arguments) {
      if (arguments == null || arguments.isEmpty) return;

      final List<int> onlineIds = (arguments[0] as List<dynamic>)
          .map((e) => e as int)
          .toList();

      setState(() {
        onlineSnapshot = onlineIds.toSet();

        // Apply snapshot to existing users
        for (var id in onlineSnapshot) {
          final index = users.indexWhere((u) => u.id == id);
          if (index != -1) {
            users[index].isOnline = true;
          } else {
            // Add unknown user if not yet in list
            users.add(
              UIUser(id: id, username: "Unknown", email: "", isOnline: true),
            );
          }
        }
      });
    });

    try {
      await hubConnection.start();
      debugPrint("✅ SignalR Connected: ${hubConnection.connectionId}");
    } catch (e) {
      debugPrint("❌ SignalR Error: $e");
    }
  }

  @override
  void dispose() {
    hubConnection.stop();
    super.dispose();
  }

  // ----------------------------
  // UI
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Welcome, ${widget.currentUser.username}")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
          ? const Center(child: Text("No users found"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.blueAccent),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: user.isOnline ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      user.username,
                      style: const TextStyle(fontSize: 18),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailsPage(
                            currentUserId: widget.currentUser.id,
                            selectedUserId: user.id,
                            getMessagesUseCase: widget.getMessagesUseCase,
                            sendMessageUseCase: widget.sendMessageUseCase,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BroadcastPage(
                    currentUserId: widget.currentUser.id,
                    sendBrodcastMessageUseCase: widget.sendBrodcastMessage,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.campaign),
            label: const Text("Broadcast"),
          ),
        ),
      ),
    );
  }
}
