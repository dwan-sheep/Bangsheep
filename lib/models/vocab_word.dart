/// 一个生词条目：包含单词本身、词典释义、以及它在字幕里的真实例句。
class VocabWord {
  final String word; // 词形还原后的原形
  final String? phonetic; // 音标
  final String? definition; // 中文释义
  final int? frequency; // 词频排名，越小越常见；null 表示词典未收录
  final String? tag; // 考试/难度标签，如 CET4 / 考研 / 雅思
  final String example; // 字幕原句（真实语境）
  final int count; // 在字幕中出现的次数

  const VocabWord({
    required this.word,
    this.phonetic,
    this.definition,
    this.frequency,
    this.tag,
    required this.example,
    required this.count,
  });
}
