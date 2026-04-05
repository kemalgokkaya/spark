import 'dart:ui';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spark_app/features/home/screens/home_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:spark_app/firebase_options.dart';

class NotificationService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin? _localNotifications;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    // Bildirim izni iste
    await _requestPermission();
    
    // Local notifications ayarla
    await _setupLocalNotifications();
    
    // FCM token al ve kaydet
    await _getAndSaveToken();
    
    // Foreground mesajları dinle
    _listenForegroundMessages();
    
    // Arka plan mesajlarını dinle
    _listenBackgroundMessages();
    
    // Bildirime tıklanınca (Uygulama kapalıyken)
    _handleNotificationTap();
  }

  // İzin iste
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    
    print('Bildirim izni: ${settings.authorizationStatus}');
  }

  // Local notifications ayarla
  Future<void> _setupLocalNotifications() async {
    _localNotifications = FlutterLocalNotificationsPlugin();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications!.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        _handleNotificationPayload(response.payload);
      },
    );

    // Android bildirim kanalı oluştur
    const androidChannel = AndroidNotificationChannel(
      'spark_matches',
      'Eşleşmeler',
      description: 'Yeni eşleşme bildirimleri',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    await _localNotifications!
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  // FCM token al
  Future<void> _getAndSaveToken() async {
    try {
      final token = await _messaging.getToken();
      
      if (token != null) {
        print('FCM Token: $token');
        
        // Token'ı Firestore'a kaydet
        final uid = FirebaseAuth.instance.currentUser?.uid;
        
        if (uid != null) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .set({
                'fcmToken': token,
                'tokenUpdatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true));
        }
        
        // Token yenilenince güncelle
        _messaging.onTokenRefresh.listen((newToken) async {
          final currentUid = FirebaseAuth.instance.currentUser?.uid;
          if (currentUid != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(currentUid)
                .update({'fcmToken': newToken});
          }
        });
      }
    } catch (e) {
      print('FCM token hatası: $e');
    }
  }

  // Foreground mesajları dinle
  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground mesaj: ${message.notification?.title}');
      
      // Uygulama açıkken local notification göster
      _showLocalNotification(message);
    });
  }

  // Arka plan mesajları (Uygulama arka plandayken tıklanma)
  void _listenBackgroundMessages() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Bildirime tıklandı: ${message.data}');
      _handleNotificationPayload(message.data['type']);
    });
  }

  // Uygulama kapalıyken bildirime tıklama
  void _handleNotificationTap() async {
    final initialMessage = await _messaging.getInitialMessage();
    
    if (initialMessage != null) {
      _handleNotificationPayload(initialMessage.data['type']);
    }
  }

  // Local notification göster
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'spark_matches',
      'Eşleşmeler',
      channelDescription: 'Yeni eşleşme bildirimleri',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFE8445A),
      enableVibration: true,
      playSound: true,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _localNotifications?.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      notification.title,
      notification.body,
      notificationDetails,
      payload: message.data['type'],
    );
  }

  // Bildirim payload'ını işle
  void _handleNotificationPayload(String? type) {
    if (type == null) return;
    
    switch (type) {
      case 'match':
        // Eşleşmeler sekmesine git
        try {
          Get.find<HomeController>().currentIndex.value = 1;
        } catch (e) {
          Get.offAllNamed('/home');
        }
        break;
      default:
        Get.offAllNamed('/home');
    }
  }

  // Eşleşme bildirimi gönder (Local Test İçin)
  Future<void> sendMatchNotification({
    required String matchedUserName,
    String? toUserToken,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'spark_matches',
      'Eşleşmeler',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFFE8445A),
      enableVibration: true,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _localNotifications?.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '🎉 Yeni Eşleşme!',
      '$matchedUserName seninle eşleşti!',
      notificationDetails,
      payload: 'match',
    );
  }
}

// Arka plan mesaj handler — class dışında top-level olmalı
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('Arka plan mesaj: ${message.messageId}');
}
