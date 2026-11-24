const fallback = {
  'Motivation': 'Small steps still move you forward.',
  'Focus': 'Give the present task your full attention.',
  'Growth': 'Practice makes room for progress.',
  'Calm': 'Make space for a quiet moment.',
};
String localQuote(String category) => fallback[category] ?? fallback.values.first;
String dayKey(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
