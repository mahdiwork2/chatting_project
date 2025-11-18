import 'package:chat_app_flutter/domain/usecases/send_brodcast_message.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'domain/usecases/login_user.dart';
import 'domain/usecases/signup_user_case.dart';
import 'domain/usecases/get_users.dart';
import 'domain/usecases/get_messages_between_users.dart';
import 'domain/usecases/send_message.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/message_repository_impl.dart';
import 'data/datasources/remote_data_source.dart';
import 'data/datasources/message_remote_data_source.dart';
import 'presentation/pages/login_page.dart';

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print(
    '📩 Background message received: ${message.notification?.title} / ${message.notification?.body}',
  );
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize local notifications
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings();
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Background handlerbu
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final baseUrl = 'http://192.168.10.180:5001';

  final remoteDataSource = UserRemoteDataSource(baseUrl: baseUrl);
  final userRepository = UserRepositoryImpl(remoteDataSource: remoteDataSource);

  final messageRemoteDataSource = MessageRemoteDataSource(baseUrl: baseUrl);
  final messageRepository = MessageRepositoryImpl(messageRemoteDataSource);

  final loginUseCase = LoginUseCase(userRepository);
  final signUpUseCase = SignUpUseCase(userRepository);
  final getUsersUseCase = GetUsersUserCase(userRepository);
  final getMessagesUseCase = GetMessagesBetweenUsersUseCase(messageRepository);
  final sendMessageUseCase = SendMessageUseCase(messageRepository);
  final sendBrodcastMessageUseCase = SendBrodcastMessage(messageRepository);

  // FCM token refresh listener
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    print('🔄 FCM token refreshed: $newToken');
  });

  runApp(
    MyApp(
      loginUseCase: loginUseCase,
      signUpUseCase: signUpUseCase,
      getUsersUseCase: getUsersUseCase,
      getMessagesUseCase: getMessagesUseCase,
      sendMessageUseCase: sendMessageUseCase,
      sendBrodcastMessage: sendBrodcastMessageUseCase,
    ),
  );
}

class MyApp extends StatelessWidget {
  final LoginUseCase loginUseCase;
  final SignUpUseCase signUpUseCase;
  final GetUsersUserCase getUsersUseCase;
  final GetMessagesBetweenUsersUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final SendBrodcastMessage sendBrodcastMessage;
  const MyApp({
    super.key,
    required this.loginUseCase,
    required this.signUpUseCase,
    required this.getUsersUseCase,
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    required this.sendBrodcastMessage,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(
        loginUseCase: loginUseCase,
        signUpUseCase: signUpUseCase,
        getUsersUseCase: getUsersUseCase,
        getMessagesUseCase: getMessagesUseCase,
        sendMessageUseCase: sendMessageUseCase,
        sendBrodcastMessage: sendBrodcastMessage,
      ),
    );
  }
}
