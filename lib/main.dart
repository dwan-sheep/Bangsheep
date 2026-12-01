import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'core/dictionary.dart';
import 'core/vocab_generator.dart';
import 'models/vocab_word.dart';

void main() {
  runApp(const SubtitleVocabApp());
}

class SubtitleVocabApp extends StatelessWidget {
  const SubtitleVocabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '字幕生词本',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Dictionary? _dict;
  final TextEditingController _controller = TextEditingController();
  List<VocabWord> _words = const [];
  String _status = '正在载入词典…';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final jsonStr = await rootBundle.loadString('assets/dictionary.json');
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    final sample = await rootBundle.loadString('samples/sample.srt');
    setState(() {
      _dict = Dictionary.fromJsonMap(map);
      _controller.text = sample;
      _status = '已载入词典（${_dict!.keys.length} 词）与示例字幕';
    });
  }

  void _generate() {
    final dict = _dict;
    if (dict == null) return;
    final words = VocabGenerator.generate(_controller.text, dict);
    setState(() {
      _words = words;
      _status = '共生成 ${words.length} 个生词';
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('字幕生词本 · Demo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 6,
                  minLines: 4,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: '粘贴或编辑字幕内容',
                    hintText: '支持 SRT / VTT 格式',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _generate,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('生成生词本'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(_status, style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: _words.isEmpty
                ? const Center(child: Text('点击「生成生词本」开始'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: _words.length,
                    itemBuilder: (context, i) => _WordCard(word: _words[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  final VocabWord word;
  const _WordCard({required this.word});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unknown = word.definition == null;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  word.word,
                  style: theme.textTheme.titleLarge!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                if (word.phonetic != null)
                  Text(
                    word.phonetic!,
                    style: theme.textTheme.bodySmall!
                        .copyWith(color: Colors.grey),
                  ),
                const Spacer(),
                if (word.tag != null) _chip(word.tag!),
                if (word.frequency != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: _chip('词频 #${word.frequency}'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              unknown ? '（词典未收录，正式版将用完整 ECDICT）' : word.definition!,
              style: unknown
                  ? theme.textTheme.bodyMedium!.copyWith(color: Colors.orange)
                  : theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Text(
              '例：${word.example}',
              style: theme.textTheme.bodySmall!.copyWith(
                fontStyle: FontStyle.italic,
                color: Colors.blueGrey,
              ),
            ),
            Text(
              '出现 ${word.count} 次',
              style: theme.textTheme.labelSmall!.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, color: Colors.indigo),
      ),
    );
  }
}
