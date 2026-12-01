import '../models/vocab_word.dart';
import 'dictionary.dart';
import 'subtitle_parser.dart';
import 'word_extractor.dart';

/// 核心流程：字幕 -> 生词本。
class VocabGenerator {
  static List<VocabWord> generate(String subtitleText, Dictionary dict) {
    final lines = SubtitleParser.parseLines(subtitleText);
    final acc = <String, _Acc>{};

    for (final line in lines) {
      for (final w in WordExtractor.extract(line, dict.keys)) {
        final a = acc.putIfAbsent(w, () => _Acc());
        a.count++;
        if (a.example.isEmpty) a.example = line;
      }
    }

    final result = <VocabWord>[];
    acc.forEach((w, a) {
      final e = dict.lookup(w);
      result.add(VocabWord(
        word: w,
        phonetic: e?.phonetic,
        definition: e?.definition,
        frequency: e == null || e.frequency == 0 ? null : e.frequency,
        tag: e == null || e.tag.isEmpty ? null : e.tag,
        example: a.example,
        count: a.count,
      ));
    });

    // 排序：已收录的按词频（常见在前），未收录的按出现次数靠前。
    result.sort((a, b) {
      final aKnown = a.frequency != null;
      final bKnown = b.frequency != null;
      if (aKnown && bKnown) return a.frequency!.compareTo(b.frequency!);
      if (aKnown) return -1;
      if (bKnown) return 1;
      return b.count.compareTo(a.count);
    });
    return result;
  }
}

class _Acc {
  int count = 0;
  String example = '';
}
