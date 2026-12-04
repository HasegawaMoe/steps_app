import 'package:flutter/foundation.dart';
import 'package:steps_app/data/notion_api_client.dart';

class EditController {
  final notionApiClient = NotionApiClient();

  Future<int> delete(String id) async{
    return await notionApiClient.delete(id);
  }

  Future<int> update(String memo, String id) async{
    return await notionApiClient.update(memo, id);
  }
}