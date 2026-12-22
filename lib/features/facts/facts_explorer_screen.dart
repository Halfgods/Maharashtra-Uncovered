import 'package:maharashtra_uncovered/core/api/models.dart';
import 'package:maharashtra_uncovered/core/data/heritage_repository.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';
import 'package:maharashtra_uncovered/core/widgets/circle_icon_button.dart';
import 'package:maharashtra_uncovered/features/facts/ai_facts_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

typedef FactLoader = Future<FactResult> Function(
  String query,
  String lang,
  bool refresh,
);

/// Standalone interactive page backed by `GET /fact`.
class FactsExplorerScreen extends StatelessWidget {
  const FactsExplorerScreen({super.key, this.initialQuery, this.loader});

  final String? initialQuery;
  final FactLoader? loader;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    background: AppColors.surface,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const ChatbotIcon(size: 28),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heritage Facts',
                          style: AppText.heading(
                            size: 22,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Ask the AI guide about any place',
                          style: AppText.body(
                            size: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                child: FactExplorerPanel(
                  initialQuery: initialQuery,
                  loader: loader,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive `/fact` search with loading, error and rendered answer states.
class FactExplorerPanel extends StatefulWidget {
  const FactExplorerPanel({super.key, this.initialQuery, this.loader});

  final String? initialQuery;
  final FactLoader? loader;

  @override
  State<FactExplorerPanel> createState() => _FactExplorerPanelState();
}

class _FactExplorerPanelState extends State<FactExplorerPanel> {
  static const _suggestions = [
    'Harishchandragad Fort',
    'Ajanta Caves',
    'Raigad Fort',
    'Shivneri Fort',
  ];

  late final TextEditingController _controller;
  String _language = HeritageRepository.instance.storyLanguage;
  bool _loading = false;
  bool _hasAsked = false;
  String? _error;
  String? _inputError;
  String? _askedQuery;
  FactResult? _result;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery?.trim() ?? '';
    _controller = TextEditingController(text: initial);
    if (initial.isNotEmpty) {
      _loading = true;
      _hasAsked = true;
      _askedQuery = initial;
      _start(initial, _language, false);
    }
  }

  @override
  void didUpdateWidget(covariant FactExplorerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.initialQuery?.trim() ?? '';
    if (next.isNotEmpty && next != oldWidget.initialQuery?.trim()) {
      _controller.text = next;
      setState(() {
        _loading = true;
        _hasAsked = true;
        _askedQuery = next;
        _error = null;
      });
      _start(next, _language, false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start(String query, String lang, bool refresh) async {
    final id = ++_requestId;
    final loader =
        widget.loader ??
        (String q, String l, bool r) =>
            HeritageRepository.instance.fact(q, lang: l, refresh: r);
    try {
      final result = await loader(query, lang, refresh);
      if (!mounted || id != _requestId) return;
      setState(() {
        _loading = false;
        _result = result;
        _error = null;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _loading = false;
        _result = null;
        _error =
            'Could not load the facts. Check your connection and try again.';
      });
    }
  }

  void _ask({bool refresh = false}) {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      setState(() => _inputError = 'Enter a place or question first.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _inputError = null;
      _error = null;
      _askedQuery = query;
      _hasAsked = true;
      _loading = true;
      if (refresh) _result = null;
    });
    _start(query, _language, refresh);
  }

  void _selectLanguage(String code) {
    if (code == _language) return;
    HeritageRepository.instance.storyLanguage = code;
    setState(() => _language = code);
    if (_hasAsked && _askedQuery != null) {
      setState(() => _loading = true);
      _start(_askedQuery!, code, false);
    }
  }

  void _pickSuggestion(String query) {
    _controller.text = query;
    _ask();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Language',
                style: AppText.body(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColors.textMuted,
                  letterSpacing: 1,
                ),
              ),
            ),
            for (final entry in HeritageRepository.storyLanguages.entries) ...[
              const SizedBox(width: 6),
              _LanguagePill(
                label: entry.value,
                selected: _language == entry.key,
                onTap: () => _selectLanguage(entry.key),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _ask(),
          onChanged: (_) {
            if (_inputError != null) setState(() => _inputError = null);
          },
          decoration: InputDecoration(
            hintText: 'Ask about a fort, cave or temple…',
            prefixIcon: const Icon(Icons.auto_awesome_rounded, size: 19),
            suffixIcon: IconButton(
              tooltip: 'Ask',
              onPressed: _loading ? null : () => _ask(),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
            errorText: _inputError,
          ),
        ),
        if (!_hasAsked && !_loading && _result == null) ...[
          const SizedBox(height: 14),
          const _EmptyPrompt(),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final suggestion in _suggestions)
                _SuggestionPill(
                  label: suggestion,
                  onTap: () => _pickSuggestion(suggestion),
                ),
            ],
          ),
        ],
        if (_loading) ...[const SizedBox(height: 16), const _LoadingCard()],
        if (_error != null && !_loading) ...[
          const SizedBox(height: 16),
          _ErrorCard(message: _error!, onRetry: () => _ask(refresh: true)),
        ],
        if (!_loading && _error == null && _result != null) ...[
          const SizedBox(height: 16),
          _FactAnswerView(
            key: ValueKey('fact-$_askedQuery-$_language'),
            result: _result!,
            query: _askedQuery ?? _controller.text.trim(),
          ),
        ],
      ],
    );
  }
}

class _EmptyPrompt extends StatelessWidget {
  const _EmptyPrompt();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: ChatbotIcon(size: 24),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Curious about a place?',
                  style: AppText.body(size: 13.5, weight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  'Ask about its history, builders, legends or architecture. Answers come with clickable sources.',
                  style: AppText.body(
                    size: 12,
                    color: AppColors.textMuted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.maroon,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Consulting the archives…',
            style: AppText.body(size: 13.5, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'This can take a few seconds.',
            style: AppText.body(size: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 20,
            color: Color(0xFFB3261E),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: AppText.body(
                    size: 12.5,
                    color: AppColors.textPrimary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FactAnswerView extends StatelessWidget {
  const _FactAnswerView({super.key, required this.result, required this.query});

  final FactResult result;
  final String query;

  Widget _buildBlock(_FactBlock block) {
    return switch (block) {
      _HeadingBlock(:final text) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.maroon,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text.toUpperCase(),
                style: AppText.body(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
      _ParagraphBlock(:final text) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.creamSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: _RichText(text, style: AppText.body(size: 13.5, height: 1.55)),
      ),
      _FactBlockItem(:final label, :final text) => _FactPointCard(
        label: label,
        text: text,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _parseResponse(result.response);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.maroon, AppColors.maroonDark],
                ),
                shape: BoxShape.circle,
              ),
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: ChatbotIcon(size: 20),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'AI Heritage Guide',
                style: AppText.heading(size: 16, weight: FontWeight.w700),
              ),
            ),
            if (result.source.trim().isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  result.source.trim(),
                  style: AppText.body(
                    size: 10,
                    weight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Answer for “$query”',
          style: AppText.body(size: 11.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        if (blocks.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.creamSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              result.response.trim().isEmpty
                  ? 'No answer found. Try rephrasing the question.'
                  : result.response.trim(),
              style: AppText.body(size: 13.5, height: 1.55),
            ),
          )
        else
          ...blocks.map(_buildBlock),
        if (result.sourceLinks.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'SOURCES',
            style: AppText.body(
              size: 10.5,
              weight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final link in result.sourceLinks) _SourcePill(url: link),
            ],
          ),
        ],
      ],
    );
  }
}

class _FactPointCard extends StatelessWidget {
  const _FactPointCard({required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 14,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label.isNotEmpty) ...[
                  Text(
                    label,
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                _RichText(text, style: AppText.body(size: 13, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiny clickable cylindrical pill for one source link.
class _SourcePill extends StatelessWidget {
  const _SourcePill({required this.url});

  final String url;

  Future<void> _open(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open this source.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _sourceLabel(url);
    return Tooltip(
      message: url,
      child: Material(
        color: AppColors.surface,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.link_rounded,
                  size: 12,
                  color: AppColors.maroon,
                ),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.maroon : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.maroon : AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: AppText.body(
              size: 11.5,
              weight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionPill extends StatelessWidget {
  const _SuggestionPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cream,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_rounded,
                size: 13,
                color: AppColors.maroon,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppText.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AppColors.maroon,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RichText extends StatelessWidget {
  const _RichText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
    var index = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > index) {
        spans.add(TextSpan(text: text.substring(index, match.start)));
      }
      final bold = match.group(1);
      final italic = match.group(2);
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else if (italic != null) {
        spans.add(
          TextSpan(
            text: italic,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      index = match.end;
    }
    if (index < text.length) {
      spans.add(TextSpan(text: text.substring(index)));
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

sealed class _FactBlock {}

class _HeadingBlock extends _FactBlock {
  _HeadingBlock(this.text);
  final String text;
}

class _ParagraphBlock extends _FactBlock {
  _ParagraphBlock(this.text);
  final String text;
}

class _FactBlockItem extends _FactBlock {
  _FactBlockItem(this.label, this.text);
  final String label;
  final String text;
}

List<_FactBlock> _parseResponse(String raw) {
  final blocks = <_FactBlock>[];
  final paragraph = <String>[];

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    final text = paragraph.join(' ').trim();
    paragraph.clear();
    if (text.isNotEmpty) blocks.add(_ParagraphBlock(text));
  }

  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) {
      flushParagraph();
      continue;
    }
    if (RegExp(r'^\*?sources?\s*:', caseSensitive: false).hasMatch(line)) {
      flushParagraph();
      continue;
    }
    final headingMatch = RegExp(r'^#{1,4}\s+(.+)$').firstMatch(line);
    if (headingMatch != null) {
      flushParagraph();
      final text = _plain(headingMatch.group(1)!);
      if (text.isNotEmpty) blocks.add(_HeadingBlock(text));
      continue;
    }
    final bulletMatch = RegExp(r'^[-*•]\s+(.+)$').firstMatch(line);
    if (bulletMatch != null) {
      flushParagraph();
      final content = bulletMatch.group(1)!.trim();
      final bold = RegExp(r'^\*\*(.+?)\*\*[:\s]*(.*)$').firstMatch(content);
      if (bold != null) {
        blocks.add(
          _FactBlockItem(_plain(bold.group(1)!), bold.group(2)!.trim()),
        );
        continue;
      }
      final colon = RegExp(r'^([^:*]{2,34}):\s*(.+)$').firstMatch(content);
      if (colon != null) {
        blocks.add(
          _FactBlockItem(_plain(colon.group(1)!), colon.group(2)!.trim()),
        );
        continue;
      }
      blocks.add(_FactBlockItem('', content));
      continue;
    }
    final onlyBold = RegExp(r'^\*\*([^*]+)\*\*:?$').firstMatch(line);
    if (onlyBold != null) {
      flushParagraph();
      blocks.add(_HeadingBlock(_plain(onlyBold.group(1)!)));
      continue;
    }
    if (line.length <= 80 &&
        line.endsWith(':') &&
        !line.endsWith('http:') &&
        !line.endsWith('https:')) {
      flushParagraph();
      final text = _plain(line.substring(0, line.length - 1));
      if (text.isNotEmpty) blocks.add(_HeadingBlock(text));
      continue;
    }
    paragraph.add(line);
  }
  flushParagraph();
  return blocks;
}

String _plain(String value) => value
    .replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => m.group(1)!)
    .replaceAllMapped(RegExp(r'\*(.+?)\*'), (m) => m.group(1)!)
    .replaceAll('**', '')
    .replaceFirst(RegExp(r':\s*$'), '')
    .trim();

String _sourceLabel(String url) {
  try {
    final host = Uri.parse(url).host.replaceFirst(RegExp(r'^www\.'), '');
    if (host.isNotEmpty) return host;
  } catch (_) {
    // Fall back to a generic label for malformed URLs.
  }
  return 'Source';
}
