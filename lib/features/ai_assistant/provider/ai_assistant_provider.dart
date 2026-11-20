import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/chat_message.dart';

class AiAssistantState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final List<String> suggestions;

  AiAssistantState({
    required this.messages,
    required this.isTyping,
    required this.suggestions,
  });

  AiAssistantState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    List<String>? suggestions,
  }) {
    return AiAssistantState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}

class AiAssistantNotifier extends StateNotifier<AiAssistantState> {
  AiAssistantNotifier()
    : super(
        AiAssistantState(
          messages: [
            ChatMessage(
              text:
                  "Welcome to Maatriva AI Pediatric Assistant.\n\n"
                  "Interactive conversational AI is currently undergoing clinical validation and pediatric safety certification. "
                  "Full interactive chat will be enabled in an upcoming update.\n\n"
                  "⚠️ Medical Disclaimer: AI suggestions are for informational reference only and do not constitute medical advice or diagnoses. "
                  "For immediate health concerns, abnormal vitals, or distress, please consult a certified pediatrician or emergency medical services immediately.",
              isUser: false,
              timestamp: DateTime.now(),
            ),
          ],
          isTyping: false,
          suggestions: [
            "What features are coming soon?",
            "How do I contact my pediatrician?",
            "Where can I view live vitals?",
            "Emergency medical contacts",
          ],
        ),
      );

  void addMessage(String text) {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    // Provide an honest, immediate clinical safety reply without artificial delays or fabricated health data.
    final honestNotice = ChatMessage(
      text:
          "Thank you for your inquiry. The Maatriva AI Pediatric Assistant is currently in clinical certification and does not yet generate real-time automated diagnostic responses.\n\n"
          "To safeguard your baby's health, we never fabricate medical advice or vital metrics. Please check the real-time Vitals & Telemetry tab for live sensor readings from your smart cradle, or consult your pediatrician if you have health concerns.",
      isUser: false,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMessage, honestNotice],
      isTyping: false,
    );
  }
}

final aiAssistantProvider =
    StateNotifierProvider<AiAssistantNotifier, AiAssistantState>((ref) {
      return AiAssistantNotifier();
    });
