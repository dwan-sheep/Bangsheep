/// 解析 SRT / VTT 字幕文件，抽出每一句台词文本。
///
/// 支持格式：
/// - SRT：`序号` + `00:00:01,000 --> 00:00:04,000` + 台词
/// - VTT：`WEBVTT` 头 + 时间轴 + 台词
///
/// 本 Demo 只关注台词文本，忽略时间轴。
class SubtitleParser {
  static final RegExp _indexLine = RegExp(r'^\d+$');
  static final RegExp _htmlTag = RegExp(r'<[^>]*>');
  static final RegExp _timeLine = RegExp(r'-->');

  /// 返回按顺序排列的台词列表（已去掉序号、时间轴、HTML 标签和空行）。
  static List<String> parseLines(String content) {
    final lines = content.split(RegExp(r'\r?\n'));
    final result = <String>[];
    final buffer = <String>[];

    void flush() {
      final text = buffer.join(' ').trim();
      if (text.isNotEmpty) result.add(text);
      buffer.clear();
    }

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        flush();
        continue;
      }
      // WEBVTT 头或注释块
      if (line.startsWith('WEBVTT') || line.startsWith('NOTE')) {
        flush();
        continue;
      }
      // 序号行
      if (_indexLine.hasMatch(line)) {
        flush();
        continue;
      }
      // 时间轴行
      if (_timeLine.hasMatch(line)) {
        flush();
        continue;
      }
      // 台词行：去掉 <i> 之类的内联标签
      buffer.add(line.replaceAll(_htmlTag, ''));
    }
    flush();
    return result;
  }
}
