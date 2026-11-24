import 'package:flutter_test/flutter_test.dart';
import 'package:daily_quotes_ai/quotes.dart';
void main(){test('known category',()=>expect(localQuote('Focus'),fallback['Focus']));test('unknown category fallback',()=>expect(localQuote('unknown'),fallback.values.first));test('date formatting',()=>expect(dayKey(DateTime(2026,1,2)),'2026-01-02'));}
