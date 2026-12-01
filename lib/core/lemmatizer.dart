/// 轻量级词形还原：把变形还原成词典里能查到的原形。
///
/// 说明：这是 Demo 用的「规则 + 词典引导」简化实现，覆盖常见的不规则词和
/// 基本屈折变化（复数、过去式、现在分词、比较级）。正式版建议换成
/// 基于完整词形表的还原器（例如 simplemma 或打包完整 ECDICT 的 exchange 字段）。
class Lemmatizer {
  /// 不规则变形 -> 原形
  static const Map<String, String> _irregular = {
    'am': 'be', 'is': 'be', 'are': 'be', 'was': 'be', 'were': 'be',
    'been': 'be', 'being': 'be',
    'has': 'have', 'had': 'have', 'having': 'have',
    'does': 'do', 'did': 'do', 'done': 'do', 'doing': 'do',
    'goes': 'go', 'went': 'go', 'gone': 'go',
    'men': 'man', 'women': 'woman', 'children': 'child', 'people': 'person',
    'feet': 'foot', 'teeth': 'tooth', 'mice': 'mouse',
    'better': 'good', 'best': 'good', 'worse': 'bad', 'worst': 'bad',
    'more': 'much', 'most': 'much', 'less': 'little', 'least': 'little',
    'ran': 'run', 'came': 'come', 'became': 'become', 'began': 'begin',
    'brought': 'bring', 'bought': 'buy', 'caught': 'catch', 'chose': 'choose',
    'drove': 'drive', 'ate': 'eat', 'fell': 'fall', 'felt': 'feel',
    'fought': 'fight', 'found': 'find', 'flew': 'fly', 'forgot': 'forget',
    'gave': 'give', 'grew': 'grow', 'heard': 'hear', 'held': 'hold',
    'kept': 'keep', 'knew': 'know', 'left': 'leave', 'let': 'let',
    'lost': 'lose', 'made': 'make', 'meant': 'mean', 'met': 'meet',
    'paid': 'pay', 'put': 'put', 'read': 'read', 'said': 'say',
    'saw': 'see', 'sent': 'send', 'sat': 'sit', 'slept': 'sleep',
    'spoke': 'speak', 'spent': 'spend', 'stood': 'stand', 'took': 'take',
    'taught': 'teach', 'told': 'tell', 'thought': 'think', 'understood': 'understand',
    'woke': 'wake', 'won': 'win', 'wore': 'wear', 'wrote': 'write',
  };

  /// 以 -s 结尾但不是复数的常见词，避免被错误还原。
  static const Set<String> _noStripS = {
    'physics', 'mathematics', 'hypothesis', 'analysis', 'basis', 'crisis',
    'series', 'species', 'news', 'class', 'bus', 'glass', 'stress',
    'genius', 'address', 'success', 'business', 'progress', 'process',
    'sarcasm', 'atlas', 'canvas',
  };

  /// 返回该词的候选原形列表（按优先级），供「词典引导」选择。
  /// 如果原形不在词典中，调用方会尝试列表里的下一个。
  static List<String> candidates(String word) {
    final w = word.toLowerCase();
    final out = <String>[];

    if (_irregular.containsKey(w)) {
      out.add(_irregular[w]!);
    }

    // -ies -> -y : studies -> study
    if (w.endsWith('ies') && w.length > 4) {
      out.add('${w.substring(0, w.length - 3)}y');
    }
    // -ied -> -y : studied -> study
    if (w.endsWith('ied') && w.length > 4) {
      out.add('${w.substring(0, w.length - 3)}y');
    }
    // -es / -s 复数（排除例外）
    if (w.endsWith('es') && w.length > 4 && !_noStripS.contains(w)) {
      out.add(w.substring(0, w.length - 2));
    }
    if (w.endsWith('s') && w.length > 3 && !_noStripS.contains(w)) {
      out.add(w.substring(0, w.length - 1));
    }
    // -ed 过去式/过去分词
    if (w.endsWith('ed') && w.length > 4) {
      final base = w.substring(0, w.length - 2);
      out.add(base);
      if (base.endsWith('e')) {
        out.add(base.substring(0, base.length - 1)); // liked -> like
      } else {
        out.add('${base}e'); // hop -> hope（弱规则，仅作候选）
      }
    }
    // -ing 现在分词
    if (w.endsWith('ing') && w.length > 5) {
      final base = w.substring(0, w.length - 3);
      out.add(base);
      // 双写辅音：running -> run
      if (base.length >= 2 && base[base.length - 1] == base[base.length - 2]) {
        out.add(base.substring(0, base.length - 1));
      }
      // 去 e：making -> make
      out.add('${base}e');
    }
    // -er / -est 比较级最高级
    if (w.endsWith('est') && w.length > 5) {
      out.add(w.substring(0, w.length - 3));
      out.add('${w.substring(0, w.length - 2)}e'); // nicest -> nice
    }
    if (w.endsWith('er') && w.length > 4) {
      out.add(w.substring(0, w.length - 2));
      out.add('${w.substring(0, w.length - 1)}e'); // nicer -> nice
    }

    return out;
  }
}
