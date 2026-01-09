import 'package:tflite_flutter/tflite_flutter.dart';
import 'tokenizer_service.dart';

class EmbeddingService {
  static final EmbeddingService _instance = EmbeddingService._internal();
  factory EmbeddingService() => _instance;
  EmbeddingService._internal();

  late Interpreter _interpreter;

  Future<void> init() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/all-MiniLM-L6-v2-quant.tflite',
      options: InterpreterOptions()..threads = 4,
    );
  }

  List<double> embed(String text) {
    final inputIds = TokenizerService().tokenizer.tokenize(text);

    final input = [inputIds];
    final output = List.generate(1, (_) => List.filled(384, 0.0));

    _interpreter.run(input, output);
    return output.first;
  }
}
