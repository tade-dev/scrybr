import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/ingestion/domain/entities/source_type.dart';

class CorpusSidebar extends StatelessWidget {
  const CorpusSidebar({
    super.key,
    required this.entries,
    required this.selectedId,
    required this.corpusFolder,
    required this.onEntryTap,
    required this.onNew,
    required this.onPickFolder,
  });

  final List<CorpusEntry> entries;
  final String? selectedId;
  final String? corpusFolder;
  final ValueChanged<CorpusEntry> onEntryTap;
  final VoidCallback onNew;
  final VoidCallback onPickFolder;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;

    return Container(
      width: 288,
      decoration: BoxDecoration(
        color: cs.muted.withValues(alpha: 0.4),
        border: Border(right: BorderSide(color: cs.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Brand(cs: cs),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: ShadButton.outline(
              width: double.infinity,
              onPressed: onNew,
              leading: const Icon(Icons.add, size: 16),
              child: const Text("New document"),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
            child: Row(
              children: [
                Text(
                  "DOCUMENTS",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: cs.mutedForeground,
                  ),
                ),
                const Spacer(),
                Text(
                  "${entries.length}",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cs.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? _EmptyList(cs: cs)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _EntryTile(
                        entry: entry,
                        selected: entry.id == selectedId,
                        cs: cs,
                        onTap: () => onEntryTap(entry),
                      );
                    },
                  ),
          ),
          _FolderFooter(
            cs: cs,
            corpusFolder: corpusFolder,
            onPickFolder: onPickFolder,
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.cs});

  final ShadColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.edit_note, size: 18, color: cs.primaryForeground),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Scrybr",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: cs.foreground,
                ),
              ),
              Text(
                "Markdown corpus",
                style: TextStyle(fontSize: 11, color: cs.mutedForeground),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatefulWidget {
  const _EntryTile({
    required this.entry,
    required this.selected,
    required this.cs,
    required this.onTap,
  });

  final CorpusEntry entry;
  final bool selected;
  final ShadColorScheme cs;
  final VoidCallback onTap;

  @override
  State<_EntryTile> createState() => _EntryTileState();
}

class _EntryTileState extends State<_EntryTile> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final cs = widget.cs;
    final bg = widget.selected
        ? cs.accent
        : _hovering
        ? cs.accent.withValues(alpha: 0.5)
        : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                _sourceIcon(widget.entry.sourceType),
                size: 16,
                color: widget.selected
                    ? cs.accentForeground
                    : cs.mutedForeground,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: cs.foreground,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      "${widget.entry.wordCount} words",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: cs.mutedForeground),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.cs});

  final ShadColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          "No documents yet.\nConvert something to get started.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: cs.mutedForeground,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _FolderFooter extends StatelessWidget {
  const _FolderFooter({
    required this.cs,
    required this.corpusFolder,
    required this.onPickFolder,
  });

  final ShadColorScheme cs;
  final String? corpusFolder;
  final VoidCallback onPickFolder;

  @override
  Widget build(BuildContext context) {
    final segments = corpusFolder == null
        ? const <String>[]
        : corpusFolder!.split(RegExp(r"[\\/]")).where((s) => s.isNotEmpty);
    final label = segments.isEmpty ? "No folder selected" : segments.last;

    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.border)),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onPickFolder,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 16,
                  color: cs.mutedForeground,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Corpus folder",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                          color: cs.mutedForeground,
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: cs.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.unfold_more, size: 14, color: cs.mutedForeground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _sourceIcon(SourceType type) {
  switch (type) {
    case SourceType.text:
      return Icons.notes;
    case SourceType.url:
      return Icons.link;
    case SourceType.file:
      return Icons.description_outlined;
  }
}
