import 'package:flutter/material.dart';

class ChatMessage {
  final String id;
  final String message;
  final String response;
  final DateTime timestamp;
  final bool isUser;

  ChatMessage({
    required this.id,
    required this.message,
    required this.response,
    required this.timestamp,
    required this.isUser,
  });

  // Factory constructor for creating a ChatMessage from a map (e.g., JSON)
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      message: json['message'] as String,
      response: json['response'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isUser: json['isUser'] as bool,
    );
  }

  // Method for converting a ChatMessage to a map (e.g., JSON)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'response': response,
      'timestamp': timestamp.toIso8601String(),
      'isUser': isUser,
    };
  }
}