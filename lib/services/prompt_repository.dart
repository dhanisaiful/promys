import '../models/home_data.dart';
import 'prompt_service.dart';

class PromptRepository {
  static Future<HomeData> getHomeData() async {
    final jsonMap = await PromptService.fetchJson();
    return HomeData.fromJson(jsonMap);
  }
}