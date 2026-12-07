// Scaffolds a feature with every layer, wired into the app.
//
//   dart run tool/new_feature.dart order
//   dart run tool/new_feature.dart category --plural categories --path /api/v1/product-categories
//
// Creates lib/features/<plural>/ (entity, model, datasource on BaseRemoteDataSource, repository with
// guard, usecase, PagedCubit, and a page with SmartPagedListView), then adds the endpoint, the
// route, the page and the DI registrations at the `// @generator:` markers.
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty || args.first.startsWith('-')) {
    stderr.writeln('Usage: dart run tool/new_feature.dart <name> [--plural <plural>] [--path </api/v1/...>]');
    exit(64);
  }

  final name = _snake(args.first);
  final plural = _option(args, '--plural') ?? _pluralOf(name);
  final path = _option(args, '--path') ?? '/api/v1/${plural.replaceAll('_', '-')}';
  final names = _Names(name, plural);

  final root = Directory('lib/features/${names.snakes}');
  if (root.existsSync()) {
    stderr.writeln('lib/features/${names.snakes} already exists.');
    exit(1);
  }

  final files = <String, String>{
    'domain/entities/${names.snake}.dart': _entity,
    'data/models/${names.snake}_model.dart': _model,
    'data/datasources/${names.snake}_remote_data_source.dart': _dataSource,
    'domain/repositories/${names.snake}_repository.dart': _repository,
    'data/repositories/${names.snake}_repository_impl.dart': _repositoryImpl,
    'domain/usecases/get_${names.snakes}_usecase.dart': _useCase,
    'presentation/cubit/${names.snakes}_cubit.dart': _cubit,
    'presentation/pages/${names.snakes}_page.dart': _page,
  };

  for (final entry in files.entries) {
    final file = File('${root.path}/${entry.key}');
    file.createSync(recursive: true);
    file.writeAsStringSync(names.fill(entry.value));
    stdout.writeln('  created ${file.path}');
  }

  final feature = 'package:secondary_sales/features/${names.snakes}';
  _insert('lib/core/network/api_endpoints.dart', '  // @generator:endpoints', [
    "  /// ${names.Plural}",
    "  static const ${names.camels} = '$path';",
    '',
  ]);
  _insert('lib/core/routes/app_routes.dart', '  // @generator:routes', [
    "  static const String ${names.camels} = '/${names.camels}';",
    '',
  ]);
  _insert('lib/core/routes/app_pages.dart', '// @generator:imports', [
    "import '$feature/presentation/pages/${names.snakes}_page.dart';",
  ]);
  _insert('lib/core/routes/app_pages.dart', '      // @generator:pages', [
    '      AppRoutes.${names.camels} => const ${names.Plural}Page(),',
  ]);
  _insert('lib/core/di/service_locator.dart', '// @generator:imports', [
    "import '$feature/data/datasources/${names.snake}_remote_data_source.dart';",
    "import '$feature/data/repositories/${names.snake}_repository_impl.dart';",
    "import '$feature/domain/repositories/${names.snake}_repository.dart';",
    "import '$feature/domain/usecases/get_${names.snakes}_usecase.dart';",
    "import '$feature/presentation/cubit/${names.snakes}_cubit.dart';",
  ]);
  _insert('lib/core/di/service_locator.dart', '  // @generator:di', [
    '  ///! Features - ${names.Plural}',
    '  sl.registerLazySingleton<${names.Name}RemoteDataSource>(() => ${names.Name}RemoteDataSourceImpl(apiClient: sl()));',
    '  sl.registerLazySingleton<${names.Name}Repository>(() => ${names.Name}RepositoryImpl(remoteDataSource: sl()));',
    '  sl.registerLazySingleton(() => Get${names.Plural}UseCase(sl()));',
    '  sl.registerFactory(() => ${names.Plural}Cubit(sl()));',
    '',
  ]);

  stdout
    ..writeln('\nDone. Open it with: Navigator.of(context).pushNamed(AppRoutes.${names.camels});')
    ..writeln('Then fill in the fields of ${names.Name} / ${names.Name}Model from the API response.');
}

String? _option(List<String> args, String flag) {
  final index = args.indexOf(flag);
  return index >= 0 && index + 1 < args.length ? args[index + 1] : null;
}

String _snake(String input) => input
    .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}')
    .replaceAll(RegExp(r'[\s-]+'), '_')
    .toLowerCase();

String _pluralOf(String word) {
  if (RegExp(r'[^aeiou]y$').hasMatch(word)) return '${word.substring(0, word.length - 1)}ies';
  if (RegExp(r'(s|x|z|ch|sh)$').hasMatch(word)) return '${word}es';
  return '${word}s';
}

/// Adds [lines] just above the [marker] line of [path].
void _insert(String path, String marker, List<String> lines) {
  final file = File(path);
  final text = file.readAsStringSync();
  final newline = text.contains('\r\n') ? '\r\n' : '\n';
  final at = text.indexOf(marker);
  if (at < 0) {
    stderr.writeln('  !! marker "$marker" not found in $path — add these lines yourself:\n${lines.join('\n')}');
    return;
  }
  final lineStart = text.lastIndexOf('\n', at) + 1;
  file.writeAsStringSync(text.replaceRange(lineStart, lineStart, '${lines.join(newline)}$newline'));
  stdout.writeln('  updated $path');
}

// ignore_for_file: non_constant_identifier_names
class _Names {
  _Names(this.snake, this.snakes);

  final String snake;
  final String snakes;

  String get Name => _pascal(snake);
  String get Plural => _pascal(snakes);
  String get camels => Plural[0].toLowerCase() + Plural.substring(1);

  static String _pascal(String s) => s.split('_').where((p) => p.isNotEmpty).map((p) => p[0].toUpperCase() + p.substring(1)).join();

  String fill(String template) => template
      .replaceAll('__Plural__', Plural)
      .replaceAll('__Name__', Name)
      .replaceAll('__camels__', camels)
      .replaceAll('__snakes__', snakes)
      .replaceAll('__snake__', snake);
}

const _entity = r'''import 'package:equatable/equatable.dart';

/// TODO: add the fields the API sends.
class __Name__ extends Equatable {
  final int id;
  final String name;

  const __Name__({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}
''';

const _model = r'''import 'package:secondary_sales/core/utils/json_parser.dart';
import 'package:secondary_sales/features/__snakes__/domain/entities/__snake__.dart';

class __Name__Model extends __Name__ {
  const __Name__Model({required super.id, required super.name});

  factory __Name__Model.fromJson(Map<String, dynamic> json) {
    return __Name__Model(
      id: JsonParser.toInt(json['id']) ?? 0,
      name: JsonParser.toStringValue(json['name']) ?? '',
    );
  }
}
''';

const _dataSource = r'''import 'package:secondary_sales/core/base/base_remote_data_source.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/network/api_client.dart';
import 'package:secondary_sales/core/network/api_endpoints.dart';
import 'package:secondary_sales/features/__snakes__/data/models/__snake___model.dart';

abstract class __Name__RemoteDataSource {
  Future<Paged<__Name__Model>> get__Plural__({required int page, String? search});
}

class __Name__RemoteDataSourceImpl extends BaseRemoteDataSource implements __Name__RemoteDataSource {
  __Name__RemoteDataSourceImpl({required ApiClient apiClient}) : super(apiClient);

  @override
  Future<Paged<__Name__Model>> get__Plural__({required int page, String? search}) => getPaged(
    ApiEndpoints.__camels__,
    page: page,
    query: {if (search != null && search.isNotEmpty) 'search': search},
    item: __Name__Model.fromJson,
  );
}
''';

const _repository = r'''import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/__snakes__/domain/entities/__snake__.dart';

abstract class __Name__Repository {
  Future<Either<Failure, Paged<__Name__>>> get__Plural__({required int page, String? search});
}
''';

const _repositoryImpl = r'''import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/guard.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/__snakes__/data/datasources/__snake___remote_data_source.dart';
import 'package:secondary_sales/features/__snakes__/domain/entities/__snake__.dart';
import 'package:secondary_sales/features/__snakes__/domain/repositories/__snake___repository.dart';

class __Name__RepositoryImpl implements __Name__Repository {
  final __Name__RemoteDataSource remoteDataSource;

  __Name__RepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, Paged<__Name__>>> get__Plural__({required int page, String? search}) =>
      guard<Paged<__Name__>>(() => remoteDataSource.get__Plural__(page: page, search: search));
}
''';

const _useCase = r'''import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/__snakes__/domain/entities/__snake__.dart';
import 'package:secondary_sales/features/__snakes__/domain/repositories/__snake___repository.dart';

class Get__Plural__UseCase {
  Get__Plural__UseCase(this.repository);

  final __Name__Repository repository;

  Future<Either<Failure, Paged<__Name__>>> call({required int page, String? search}) =>
      repository.get__Plural__(page: page, search: search);
}
''';

const _cubit = r'''import 'package:dartz/dartz.dart';
import 'package:secondary_sales/core/base/paged.dart';
import 'package:secondary_sales/core/base/paged_cubit.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/features/__snakes__/domain/entities/__snake__.dart';
import 'package:secondary_sales/features/__snakes__/domain/usecases/get___snakes___usecase.dart';

class __Plural__Cubit extends PagedCubit<__Name__> {
  __Plural__Cubit(this._get__Plural__);

  final Get__Plural__UseCase _get__Plural__;

  @override
  Future<Either<Failure, Paged<__Name__>>> fetch(int page) => _get__Plural__(page: page);
}
''';

const _page = r'''import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/di/service_locator.dart';
import 'package:secondary_sales/core/presentation/smart/smart.dart';
import 'package:secondary_sales/core/theme/app_colors.dart';
import 'package:secondary_sales/features/__snakes__/presentation/cubit/__snakes___cubit.dart';

// The item type comes from the cubit, so the page never names the entity — a name like `Category`
// would clash with Flutter's own.
/// TODO: titles into l10n, and a tile that shows what matters about a __Name__.
class __Plural__Page extends StatelessWidget {
  const __Plural__Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<__Plural__Cubit>(),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.bg,
          appBar: const SmartAppBar(title: '__Plural__'),
          body: SmartPagedListView(
            cubit: context.read<__Plural__Cubit>(),
            itemBuilder: (context, item, index) => SmartCard(
              padding: EdgeInsets.zero,
              child: SmartListTile(
                icon: Icons.folder_outlined,
                title: item.name,
                subtitle: '#${item.id}',
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }
}
''';
