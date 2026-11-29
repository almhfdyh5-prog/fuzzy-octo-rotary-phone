import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MikroTikProApp());
}

class MikroTikProApp extends StatelessWidget {
  const MikroTikProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدير شبكات مايكروتك الشامل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainAppShell(),
    );
  }
}

class RouterConnectionConfig {
  final String host;
  final int port;
  final String username;
  final String password;
  final String networkName;

  const RouterConnectionConfig({
    this.host = '192.168.88.1',
    this.port = 8728,
    this.username = 'admin',
    this.password = '',
    this.networkName = 'شبكة مايكروتك',
  });

  static int parsePort(String? raw, {int fallback = 8728}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final p = int.tryParse(raw.trim());
    if (p == null || p <= 0 || p > 65535) return fallback;
    return p;
  }

  RouterConnectionConfig copyWith({
    String? host,
    int? port,
    String? username,
    String? password,
    String? networkName,
  }) {
    return RouterConnectionConfig(
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      networkName: networkName ?? this.networkName,
    );
  }
}

class MikroTikApiEngine {
  final RouterConnectionConfig config;
  const MikroTikApiEngine(this.config);

  Future<T> _execute<T>(
    Future<T> Function(Socket socket) task, {
    required T Function(String errorMessage) onError,
  }) async {
    if (config.host.trim().isEmpty || config.username.trim().isEmpty) {
      return onError('يرجى إدخال عنوان الراوتر واسم المستخدم من تبويب الإعدادات.');
    }

    Socket? socket;
    try {
      socket = await Socket.connect(
        config.host.trim(),
        config.port,
