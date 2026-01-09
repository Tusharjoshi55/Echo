import 'package:flutter/material.dart';
import 'package:two/services/memory_service.dart';
import 'package:two/services/tokenizer_service.dart';
import 'services/embedding_service.dart';
import 'services/intent_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokenizerService().init();
  await EmbeddingService().init();
  await IntentService().init();
  await MemoryService().init();



  runApp(const MyApp());
}
