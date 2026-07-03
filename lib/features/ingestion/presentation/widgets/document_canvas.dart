import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:scrybr/core/utils/markdown_word_count.dart';
import 'package:scrybr/features/ingestion/domain/entities/conversion_result.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';

class DocumentCanvas extends StatefulWidget {
  const DocumentCanvas({
    super.key,
    required this.writeMode,
    required this.rawText,
    required this.result,
    required this.canSave,
    required this.onRawTextChanged,
    required this.onConvert,
    required this.onSave,
    required this.onEnterWrite,
    required this.onEnterPreview,
  });

  final bool writeMode;
  final String rawText;
  final ConversionResult? result;
  final bool canSave;
  final ValueChanged<String> onRawTextChanged;
  final VoidCallback onConvert;
  final VoidCallback onSave;
  final VoidCallback onEnterWrite;
  final VoidCallback onEnterPreview;

  @override
  State<DocumentCanvas> createState() => _DocumentCanvasState();
}

class _DocumentCanvasState extends State<DocumentCanvas> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.rawText);
  }

  @override
  void didUpdateWidget(covariant DocumentCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rawText != _controller.text) {
      _controller.text = widget.rawText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final markdown = widget.result?.markdown ?? "";
    final title = widget.result?.title ?? "Untitled draft";

    return Column(
      children: [
        _CanvasHeader(
          cs: cs,
          title: title,
          result: widget.result,
          wordCount: markdownWordCount(
            widget.writeMode ? widget.rawText : markdown,
          ),
          writeMode: widget.writeMode,
          canSave: widget.canSave,
          onConvert: widget.onConvert,
          onSave: widget.onSave,
          onEnterWrite: widget.onEnterWrite,
          onEnterPreview: widget.onEnterPreview,
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(56, 36, 56, 36),
                child: widget.writeMode
                    ? _Editor(
                        cs: cs,
                        controller: _controller,
                        onChanged: widget.onRawTextChanged,
                      )
                    : _Preview(cs: cs, markdown: markdown),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CanvasHeader extends StatelessWidget {
  const _CanvasHeader({
    required this.cs,
    required this.title,
    required this.result,
    required this.wordCount,
    required this.writeMode,
    required this.canSave,
    required this.onConvert,
    required this.onSave,
    required this.onEnterWrite,
    required this.onEnterPreview,
  });

  final ShadColorScheme cs;
  final String title;
  final ConversionResult? result;
  final int wordCount;
  final bool writeMode;
  final bool canSave;
  final VoidCallback onConvert;
  final VoidCallback onSave;
  final VoidCallback onEnterWrite;
  final VoidCallback onEnterPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: cs.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (result != null) ...[
                      _SourceBadge(cs: cs, sourceType: result!.sourceType),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        "$wordCount words",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _ModeToggle(
            cs: cs,
            writeMode: writeMode,
            onWrite: onEnterWrite,
            onPreview: onEnterPreview,
          ),
          const SizedBox(width: 10),
          if (writeMode)
            ShadButton(
              onPressed: onConvert,
              leading: const Icon(Icons.auto_awesome, size: 15),
              child: const Text("Convert"),
            )
          else
            ShadButton(
              onPressed: canSave ? onSave : null,
              leading: const Icon(Icons.save_outlined, size: 15),
              child: const Text("Save"),
            ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.cs,
    required this.writeMode,
    required this.onWrite,
    required this.onPreview,
  });

  final ShadColorScheme cs;
  final bool writeMode;
  final VoidCallback onWrite;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: cs.muted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _segment("Write", writeMode, onWrite),
          _segment("Preview", !writeMode, onPreview),
        ],
      ),
    );
  }

  Widget _segment(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? cs.background : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? cs.foreground : cs.mutedForeground,
          ),
        ),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.cs, required this.sourceType});

  final ShadColorScheme cs;
  final SourceType sourceType;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (sourceType) {
      SourceType.text => ("Text", Icons.notes),
      SourceType.url => ("URL", Icons.link),
      SourceType.file => ("File", Icons.description_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.secondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: cs.secondaryForeground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: cs.secondaryForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.cs,
    required this.controller,
    required this.onChanged,
  });

  final ShadColorScheme cs;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      cursorColor: cs.primary,
      style: TextStyle(fontSize: 15, height: 1.6, color: cs.foreground),
      decoration: InputDecoration(
        border: InputBorder.none,
        isCollapsed: true,
        hintText: "Start writing, or paste text / a URL from the toolbar...",
        hintStyle: TextStyle(
          fontSize: 15,
          height: 1.6,
          color: cs.mutedForeground,
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.cs, required this.markdown});

  final ShadColorScheme cs;
  final String markdown;

  @override
  Widget build(BuildContext context) {
    if (markdown.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 40,
              color: cs.mutedForeground,
            ),
            const SizedBox(height: 12),
            Text(
              "Nothing to preview yet",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: cs.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Write something and hit Convert, or ingest a file or URL.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: cs.mutedForeground),
            ),
          ],
        ),
      );
    }

    return Markdown(
      data: markdown,
      selectable: true,
      padding: EdgeInsets.zero,
      styleSheet: MarkdownStyleSheet(
        h1: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.3,
          color: cs.foreground,
        ),
        h2: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: cs.foreground,
        ),
        h3: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: cs.foreground,
        ),
        p: TextStyle(fontSize: 15, height: 1.7, color: cs.foreground),
        listBullet: TextStyle(fontSize: 15, height: 1.7, color: cs.foreground),
        blockquote: TextStyle(
          fontSize: 15,
          height: 1.7,
          color: cs.mutedForeground,
        ),
        blockquoteDecoration: BoxDecoration(
          border: Border(left: BorderSide(color: cs.border, width: 3)),
        ),
        blockquotePadding: const EdgeInsets.only(left: 16),
        code: TextStyle(
          fontSize: 13,
          backgroundColor: cs.muted,
          fontFamily: "monospace",
          color: cs.foreground,
        ),
        codeblockDecoration: BoxDecoration(
          color: cs.muted,
          borderRadius: BorderRadius.circular(8),
        ),
        codeblockPadding: const EdgeInsets.all(14),
        a: TextStyle(color: cs.primary, decoration: TextDecoration.underline),
        horizontalRuleDecoration: BoxDecoration(
          border: Border(top: BorderSide(color: cs.border)),
        ),
      ),
    );
  }
}
