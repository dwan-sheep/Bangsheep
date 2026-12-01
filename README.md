# 字幕生词本（Subtitle Vocab）· Demo

一个**全离线**的安卓平板英语学习应用骨架：把字幕文件导入，自动生成「生词本」，
每个词带音标、中文释义、词频、考试难度标签，以及**出自字幕的真实例句**。

> 当前是「最小闭环」Demo：字幕导入 → 生词生成 → 列表展示。用少量内置词典演示，
> 正式版可无缝替换成完整 ECDICT 词典 + 同根词 + 词组搭配。

## 技术栈

- Flutter（Dart），一套代码跑 Android / iPad
- 纯 Dart 核心逻辑，无第三方运行时依赖
- 离线词典以 JSON 打包进 assets

## 目录结构

```
lib/
├── main.dart                 # 入口 + UI
├── models/vocab_word.dart    # 生词数据模型
└── core/
    ├── subtitle_parser.dart  # 解析 SRT / VTT 字幕
    ├── lemmatizer.dart       # 词形还原（规则 + 词典引导）
    ├── word_extractor.dart   # 停用词过滤 + 生词提取
    ├── dictionary.dart       # 离线词典查询
    └── vocab_generator.dart  # 核心流程：字幕 -> 生词本
assets/dictionary.json        # Demo 词典（约 250 词）
samples/sample.srt            # 示例字幕
```

## 如何运行

> 本仓库只包含 Dart 代码（`lib/`、`assets/`、`pubspec.yaml`），
> 首次需要先生成安卓/iOS 平台脚手架（`android/` 等目录）。

1. 安装 Flutter SDK：<https://docs.flutter.dev/get-started/install>
2. 在本目录先生成平台文件：

```bash
flutter create .
```

3. 连接安卓平板（开启 USB 调试）或使用模拟器，然后运行：

```bash
flutter pub get
flutter run
```

## 核心流程（字幕 → 生词本）

```
字幕(.srt/.vtt) → 解析台词 → 分词 + 词形还原(run→run, studies→study)
   → 停用词过滤 → 词频/词典匹配 → 生词本(音标/释义/例句/词频/难度)
```

## 从 Demo 到正式版的路线

1. **换完整词典**：把 `dictionary.json` 换成 [ECDICT](https://github.com/skywind3000/ECDICT)（MIT 许可）
   精简后的 SQLite，字段含词根、词组、例句、柯林斯/牛津星级、BNC/COCA 词频。
2. **词形还原升级**：用 ECDICT 的 `exchange` 字段（时态/复数/比较级）做精确还原。
3. **同根词 / 词组搭配**：接入词根词缀数据 + 本地搭配词典（或 Datamuse API）。
4. **真正的文件导入**：加 `file_picker` 插件，直接选 `.srt` 文件，替代手动粘贴。
5. **按难度过滤**：用词频/考试标签做「只显示我不认识的词」。
6. **背词闭环**：拼写练习、间隔重复（可对接 AnkiDroid）。

## 已知限制（Demo）

- 词形还原是简化规则版，个别不规则/派生词可能不精确；
- 内置词典仅约 250 词，未收录的词会标注「词典未收录」；
- 暂未接文件选择器，用「粘贴字幕」演示。

## License

MIT
