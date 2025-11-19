import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ứng dụng flutter đơn giản',
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final controller = TextEditingController();
  String responseMessage = '';
  String GetBackEndUrl() {
    if (kIsWeb) {
      return 'http://localhost:8080';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080';
    } else {
      return 'htpp://localhost:8080';
    }
  }

  Future<void> sendName() async {
    final name = controller.text;
    // Sau khi lấy được hiển thị xóa nội dung trong controller
    controller.clear();
    final url = Uri.parse('$GetBackEndUrl/api/v1/submit');
    try {
      /// Gửi yêu cầu post tới server
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'name': name}),
          )
          .timeout(const Duration(seconds: 10));

      /// Kiểm tra phản hồi có nội dung
      if (response.body.isNotEmpty) {
        // Giải mã phản hồi từ server
        final data = json.decode(response.body);
        setState(() {
          if (data is Map && data.containsKey('message')) {
            responseMessage = data['message'].toString();
          } else {
            responseMessage = data.toString();
          }
        });
      }
    } catch (e) {
      setState(() {
        responseMessage = 'Đã xảy ra lỗi: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ứng dụng Flutter Đơn giản')),
      body: Column(
        children: [
          TextField(
            controller: controller,
            decoration: InputDecoration(labelText: 'Tên'),
          ),
          SizedBox(height: 20),
          FilledButton(onPressed: sendName, child: Text("Gửi")),
          // Hiển thị thông tin phản hồi từ server
          Text(responseMessage, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}
