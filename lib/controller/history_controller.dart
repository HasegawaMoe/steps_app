import 'package:flutter/material.dart';
import 'package:steps_app/data/notion_api_client.dart';
import 'package:steps_app/domain/record_model.dart';


class HistoryController {
  List<RecordModel> recordList = [];
  final notionApiClient = NotionApiClient();

  Future<List<RecordModel>> showRecord() async{
    return recordList = await notionApiClient.getRecord();
    // print('🌟5:$recordList');
    // return recordList;
  }

}
