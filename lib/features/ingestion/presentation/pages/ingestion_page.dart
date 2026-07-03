import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:scrybr/features/corpus/domain/entities/corpus_entry.dart';
import 'package:scrybr/features/corpus/presentation/cubit/corpus_cubit.dart';
import 'package:scrybr/features/corpus/presentation/cubit/corpus_state.dart';
import 'package:scrybr/features/corpus/presentation/widgets/corpus_sidebar.dart';
import 'package:scrybr/features/ingestion/presentation/cubit/ingestion_cubit.dart';
import 'package:scrybr/features/ingestion/presentation/cubit/ingestion_state.dart';
import 'package:scrybr/features/ingestion/presentation/widgets/document_canvas.dart';

class IngestionPage extends StatefulWidget {
  const IngestionPage({super.key});

  @override
  State<IngestionPage> createState() => _IngestionPageState();
}

class _IngestionPageState extends State<IngestionPage> {
  String? _selectedEntryId;
  bool _writeMode = true;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.background,
      body: _DropIngestArea(
        onDroppedFile: _ingestFile,
        child: MultiBlocListener(
          listeners: [
            BlocListener<CorpusCubit, CorpusState>(
              listenWhen: (p, c) =>
                  p.errorMessage != c.errorMessage && c.errorMessage != null,
              listener: (context, state) => _showError(state.errorMessage!),
            ),
            BlocListener<IngestionCubit, IngestionState>(
              listenWhen: (p, c) =>
                  p.errorMessage != c.errorMessage && c.errorMessage != null,
              listener: (context, state) => _showError(state.errorMessage!),
            ),
          ],
          child: Row(
            children: [
              BlocBuilder<CorpusCubit, CorpusState>(
                builder: (context, corpusState) {
                  return CorpusSidebar(
                    entries: corpusState.entries,
                    selectedId: _selectedEntryId,
                    corpusFolder: corpusState.corpusFolder,
                    onEntryTap: _openSavedEntry,
                    onNew: _newDocument,
                    onPickFolder: _pickCorpusFolder,
                  );
                },
              ),
              Expanded(
                child: BlocBuilder<IngestionCubit, IngestionState>(
                  builder: (context, ingestionState) {
                    final converting =
                        ingestionState.status == IngestionStatus.converting;
                    return Column(
                      children: [
                        _Toolbar(
                          cs: cs,
                          busy: converting,
                          onPickFile: _pickInputFile,
                          onIngestUrl: _ingestUrl,
                        ),
                        SizedBox(
                          height: 2,
                          child: converting
                              ? LinearProgressIndicator(
                                  minHeight: 2,
                                  backgroundColor: cs.muted,
                                  color: cs.primary,
                                )
                              : null,
                        ),
                        Expanded(
                          child: DocumentCanvas(
                            writeMode: _writeMode,
                            rawText: ingestionState.rawText,
                            result: ingestionState.result,
                            canSave: ingestionState.canSave,
                            onRawTextChanged: (value) => context
                                .read<IngestionCubit>()
                                .updateRawText(value),
                            onConvert: _convertText,
                            onSave: _saveCurrent,
                            onEnterWrite: () =>
                                setState(() => _writeMode = true),
                            onEnterPreview: () =>
                                setState(() => _writeMode = false),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _newDocument() {
    context.read<IngestionCubit>().reset();
    setState(() {
      _writeMode = true;
      _selectedEntryId = null;
    });
  }

  void _convertText() {
    context.read<IngestionCubit>().convertRawText();
    setState(() {
      _writeMode = false;
      _selectedEntryId = null;
    });
  }

  Future<void> _pickCorpusFolder() async {
    try {
      final selected = await FilePicker.getDirectoryPath();
      if (!mounted || selected == null) return;
      await context.read<CorpusCubit>().setCorpusFolder(selected);
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showError("Folder picker failed: ${error.message}");
    }
  }

  Future<void> _pickInputFile() async {
    try {
      final result = await FilePicker.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: const ["md", "txt", "html", "htm"],
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final path = result.files.single.path;
      if (path == null || path.trim().isEmpty) return;
      await _ingestFile(path);
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showError("File picker failed: ${error.message}");
    }
  }

  Future<void> _ingestFile(String path) async {
    await context.read<IngestionCubit>().convertFile(path);
    if (!mounted) return;
    setState(() {
      _writeMode = false;
      _selectedEntryId = null;
    });
  }

  Future<void> _ingestUrl(String url) async {
    await context.read<IngestionCubit>().convertUrl(url);
    if (!mounted) return;
    setState(() {
      _writeMode = false;
      _selectedEntryId = null;
    });
  }

  Future<void> _saveCurrent() async {
    final ingestionState = context.read<IngestionCubit>().state;
    final corpusState = context.read<CorpusCubit>().state;

    if (corpusState.corpusFolder == null) {
      _showError("Pick a corpus folder first.");
      return;
    }
    if (!ingestionState.canSave) {
      _showError("Convert content before saving.");
      return;
    }

    final saved = await context.read<CorpusCubit>().saveConversion(
      ingestionState.result!,
    );
    if (!mounted) return;
    setState(() => _selectedEntryId = saved.id);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Saved to corpus.")));
  }

  Future<void> _openSavedEntry(CorpusEntry entry) async {
    final markdown = await context.read<CorpusCubit>().readEntryMarkdown(entry);
    if (!mounted) return;
    context.read<IngestionCubit>().loadSavedEntry(entry, markdown);
    setState(() {
      _writeMode = false;
      _selectedEntryId = entry.id;
    });
  }
}

class _Toolbar extends StatefulWidget {
  const _Toolbar({
    required this.cs,
    required this.busy,
    required this.onPickFile,
    required this.onIngestUrl,
  });

  final ShadColorScheme cs;
  final bool busy;
  final VoidCallback onPickFile;
  final ValueChanged<String> onIngestUrl;

  @override
  State<_Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<_Toolbar> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _ingest() {
    final raw = _urlController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Paste a URL first.")));
      return;
    }
    widget.onIngestUrl(raw);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;
    _urlController.text = text;
  }

  @override
  Widget build(BuildContext context) {
    final cs = widget.cs;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cs.background,
        border: Border(bottom: BorderSide(color: cs.border)),
      ),
      child: Row(
        children: [
          ShadButton.outline(
            onPressed: widget.busy ? null : widget.onPickFile,
            leading: const Icon(Icons.upload_file, size: 16),
            child: const Text("File"),
          ),
          const SizedBox(width: 10),
          Container(width: 1, height: 24, color: cs.border),
          const SizedBox(width: 10),
          Expanded(
            child: ShadInput(
              controller: _urlController,
              placeholder: const Text("Paste a URL to convert..."),
              enabled: !widget.busy,
              onSubmitted: (_) => _ingest(),
            ),
          ),
          const SizedBox(width: 8),
          ShadButton.ghost(
            onPressed: widget.busy ? null : _paste,
            leading: const Icon(Icons.content_paste, size: 16),
            child: const Text("Paste"),
          ),
          const SizedBox(width: 6),
          ShadButton(
            onPressed: widget.busy ? null : _ingest,
            leading: const Icon(Icons.add_link, size: 16),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}

class _DropIngestArea extends StatefulWidget {
  const _DropIngestArea({required this.child, required this.onDroppedFile});

  final Widget child;
  final ValueChanged<String> onDroppedFile;

  @override
  State<_DropIngestArea> createState() => _DropIngestAreaState();
}

class _DropIngestAreaState extends State<_DropIngestArea> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (detail) {
        setState(() => _dragging = false);
        for (final file in detail.files) {
          final path = file.path;
          if (path.isEmpty) continue;
          if (!_supportedFileType(path)) continue;
          widget.onDroppedFile(path);
          break;
        }
      },
      child: Stack(
        children: [
          widget.child,
          if (_dragging)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: cs.primary.withValues(alpha: 0.06),
                  padding: const EdgeInsets.all(16),
                  child: DottedDropBorder(
                    color: cs.primary,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.file_download_outlined,
                            size: 40,
                            color: cs.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "Drop to convert",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: cs.foreground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ".md, .txt, or .html",
                            style: TextStyle(
                              fontSize: 13,
                              color: cs.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _supportedFileType(String path) {
    final ext = File(path).uri.pathSegments.isNotEmpty
        ? File(path).uri.pathSegments.last.split(".").last.toLowerCase()
        : "";
    return ext == "md" || ext == "txt" || ext == "html" || ext == "htm";
  }
}

class DottedDropBorder extends StatelessWidget {
  const DottedDropBorder({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: child,
    );
  }
}
