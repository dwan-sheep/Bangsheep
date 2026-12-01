/// 离线词典：从打包的 JSON 载入，O(1) 查询单词释义。
///
/// 正式版请把这里的 JSON 换成完整 ECDICT（skywind3000/ECDICT，MIT 许可）
/// 精简后打包进 SQLite，字段更全（词根、词组、例句、柯林斯星级等）。
class DictEntry {
  final String phonetic;
  final String definition;
  final int frequency; // 词频排名，0 表示无数据
  final String tag; // 考试/难度标签

  const DictEntry({
    required this.phonetic,
    required this.definition,
    required this.frequency,
    required this.tag,
  });

  factory DictEntry.fromJson(Map<String, dynamic> json) => DictEntry(
        phonetic: json['p'] as String? ?? '',
        definition: json['d'] as String? ?? '',
        frequency: (json['f'] as num?)?.toInt() ?? 0,
        tag: json['t'] as String? ?? '',
      );
}

class Dictionary {
  final Map<String, DictEntry> _entries = {};

  Set<String> get keys => _entries.keys.toSet();

  DictEntry? lookup(String word) => _entries[word];

  static Dictionary fromJsonMap(Map<String, dynamic> map) {
    final d = Dictionary();
    map.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        d._entries[k] = DictEntry.fromJson(v);
      }
    });
    return d;
  }
}
