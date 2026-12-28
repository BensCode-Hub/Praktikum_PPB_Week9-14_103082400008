import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modul_13/main.dart';

void main() {
  testWidgets('pesan user tampil di chat', (tester) async {
    dotenv.loadFromString(envString: 'GOOGLE_API_KEY=tes');
    await tester.pumpWidget(const ChatBotApp());

    await tester.enterText(find.byType(TextField), 'Halo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pump();

    expect(find.text('Halo'), findsOneWidget);
  });
}
