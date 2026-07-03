import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:scrybr/features/corpus/data/repositories/local_corpus_repository.dart';
import 'package:scrybr/features/corpus/domain/repositories/corpus_repository.dart';
import 'package:scrybr/features/corpus/presentation/cubit/corpus_cubit.dart';
import 'package:scrybr/features/ingestion/data/converters/file_converter.dart';
import 'package:scrybr/features/ingestion/data/converters/html_to_markdown_service.dart';
import 'package:scrybr/features/ingestion/data/converters/router_converter.dart';
import 'package:scrybr/features/ingestion/data/converters/text_converter.dart';
import 'package:scrybr/features/ingestion/data/converters/url_converter.dart';
import 'package:scrybr/features/ingestion/domain/repositories/converter.dart';
import 'package:scrybr/features/ingestion/presentation/cubit/ingestion_cubit.dart';
import 'package:scrybr/features/ingestion/presentation/pages/ingestion_page.dart';
import 'package:scrybr/shared/services/preferences_service.dart';

class ScrybrApp extends StatelessWidget {
  const ScrybrApp({super.key});

  @override
  Widget build(BuildContext context) {
    final preferencesService = PreferencesService();
    final corpusRepository = LocalCorpusRepository(preferencesService);
    final htmlService = HtmlToMarkdownService();
    final converter = RouterConverter(
      textConverter: TextConverter(),
      fileConverter: FileConverter(htmlService: htmlService),
      urlConverter: UrlConverter(htmlService: htmlService),
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CorpusRepository>.value(value: corpusRepository),
        RepositoryProvider<Converter>.value(value: converter),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CorpusCubit(corpusRepository)..initialize(),
          ),
          BlocProvider(create: (_) => IngestionCubit(converter)),
        ],
        child: ShadApp.custom(
          themeMode: ThemeMode.light,
          theme: ShadThemeData(
            brightness: Brightness.light,
            colorScheme: const ShadStoneColorScheme.light(),
          ),
          appBuilder: (context) => MaterialApp(
            title: "Scrybr",
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.light,
            theme: ThemeData.light(useMaterial3: true),
            builder: (context, child) => ShadAppBuilder(child: child),
            home: const IngestionPage(),
          ),
        ),
      ),
    );
  }
}
