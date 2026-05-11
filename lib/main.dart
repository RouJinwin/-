import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'providers/part_provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await DatabaseHelper.instance.database;

  final provider = PartProvider();
  await provider.loadAll();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const ZhuangjiApp(),
    ),
  );
}
