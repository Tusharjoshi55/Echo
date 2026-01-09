import 'tokenizer.dart';

class TokenizerService {
  static final TokenizerService _instance = TokenizerService._internal();
  factory TokenizerService() => _instance;
  TokenizerService._internal();

  late BertTokenizer tokenizer;

  Future<void> init() async {
    tokenizer = await BertTokenizer.fromAsset(
      'assets/tokenizer/vocab.txt',
      maxLen: 128,
    );
  }
}
