import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aida/app.dart';
import 'package:aida/services/ai_service.dart';
import 'package:aida/widgets/chat_bubble.dart';
import 'package:aida/widgets/send_button.dart';

void main() {
  test('sanitize strips emojis and symbols and collapses whitespace', () {
    expect(
      AiService.sanitize('Hello! 🌟 Did you know? 🐙   three hearts'),
      'Hello! Did you know? three hearts',
    );
    expect(
      AiService.sanitize('Plan - Monday, \u2022 item one'),
      'Plan - Monday, item one',
    );
    expect(AiService.sanitize('1️⃣ two'), '1 two');
  });

  testWidgets('AIDA renders header, empty chat and composer', (WidgetTester tester) async {
    await tester.pumpWidget(const AidaApp());

    expect(find.text('AIDA'), findsWidgets);
    expect(find.text('Online'), findsOneWidget);
    expect(find.byType(ChatBubble), findsNothing);
    expect(find.text('Message AIDA...'), findsOneWidget);
  });

  testWidgets('composer has mic and send; send enables only with text', (WidgetTester tester) async {
    await tester.pumpWidget(const AidaApp());

    expect(find.byIcon(Icons.mic), findsOneWidget);
    final SendButton disabledSend = tester.widget<SendButton>(find.byType(SendButton));
    expect(disabledSend.enabled, isFalse);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pumpAndSettle();

    final SendButton enabledSend = tester.widget<SendButton>(find.byType(SendButton));
    expect(enabledSend.enabled, isTrue);
  });
}
