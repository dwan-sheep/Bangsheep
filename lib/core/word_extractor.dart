import 'lemmatizer.dart';

/// 从一行台词里提取「生词」，返回还原后的原形列表（已去重）。
///
/// 采用「词典引导」策略：先看原形是否在词典里，不在就试词形还原的候选，
/// 再不在就保留原始小写形式（界面会标注为「未收录」）。
class WordExtractor {
  static const Set<String> _stopwords = {
    'a', 'an', 'the', 'and', 'or', 'but', 'if', 'then', 'else', 'so',
    'of', 'to', 'in', 'on', 'at', 'by', 'for', 'with', 'about', 'from',
    'as', 'into', 'through', 'over', 'under', 'again', 'between', 'out',
    'up', 'down', 'off', 'not', 'no', 'yes', 'this', 'that', 'these',
    'those', 'i', 'you', 'he', 'she', 'it', 'we', 'they', 'me', 'him',
    'her', 'us', 'them', 'my', 'your', 'his', 'its', 'our', 'their',
    'mine', 'yours', 'hers', 'ours', 'theirs', 'who', 'whom', 'whose',
    'what', 'which', 'when', 'where', 'why', 'how', 'is', 'are', 'was',
    'were', 'be', 'been', 'being', 'am', 'do', 'does', 'did', 'done',
    'have', 'has', 'had', 'having', 'will', 'would', 'shall', 'should',
    'can', 'could', 'may', 'might', 'must', 'very', 'too', 'just', 'only',
    'also', 'even', 'still', 'well', 'oh', 'ah', 'um', 'uh', 'hey', 'hi',
    'ok', 'okay', 'yeah', 'right', 'now', 'here', 'there', 'get', 'got',
    'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
    'ten', 'all', 'any', 'both', 'each', 'few', 'more', 'most', 'other',
    'some', 'such', 'than', 'much', 'many', 'little', 'less',
    // 常见缩写（去掉撇号后的形式）
    'dont', 'cant', 'wont', 'isnt', 'wasnt', 'arent', 'werent', 'didnt',
    'doesnt', 'havent', 'hasnt', 'couldnt', 'shouldnt', 'wouldnt', 'im',
    'ive', 'youre', 'weve', 'theyre', 'thats', 'whats', 'whos', 'lets',
    'hes', 'shes', 'id', 'ill', 'youd', 'theres', 'heres',
  };

  static List<String> extract(String text, Set<String> dictionaryKeys) {
    final raw = text.toLowerCase().split(RegExp(r"[^a-z']+"));
    final result = <String>{};

    for (var w in raw) {
      w = w.replaceAll("'", '');
      if (w.isEmpty || w.length < 2) continue;
      if (_stopwords.contains(w)) continue;

      result.add(_resolve(w, dictionaryKeys));
    }
    return result.toList();
  }

  static String _resolve(String word, Set<String> dict) {
    if (dict.contains(word)) return word;
    for (final c in Lemmatizer.candidates(word)) {
      if (dict.contains(c)) return c;
    }
    // 词典未收录：保留原始小写形式，界面会标注。
    return word;
  }
}
