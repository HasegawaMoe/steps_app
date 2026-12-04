import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:steps_app/domain/record_model.dart';
import 'package:steps_app/env/env.dart';

class NotionApiClient {
  final header = {
    'Authorization': 'Bearer ${Env.notionToken}',
    'Notion-Version': '2026-03-11',
    'Content-Type': 'application/json',
  };

  final parent = {
    "type": "data_source_id",
    'data_source_id': Env.notionDataSourceId,
  };

  // ---------- 新規追加 ----------
  Future<int> createRecord(RecordModel record) async {
    Uri url = Uri.parse('https://api.notion.com/v1/pages');

    // モデルをJsonで使えるMap型に変換
    final Map<String, dynamic> recordJson = record.toJson();
    // Map型をJsonに変換
    final body = jsonEncode({'parent': parent, 'properties': recordJson});
    final response = await http.post(url, headers: header, body: body);
    return response.statusCode;
  }

  // ---------- 一覧取得 ----------
  Future<List<RecordModel>> getRecord() async {
    Uri url = Uri.parse(
      'https://api.notion.com/v1/data_sources/${Env.notionDataSourceId}/query',
    );
    List<RecordModel> recordList = [];
    bool hasMore = true;
    String? startCursor;

    try {
      

    while (hasMore) {
      // データの取得条件を指定したものをJsonに変換
      final body = jsonEncode({
        'start_cursor': ?startCursor,
        "sorts": [
          {"property": "保存日時", "direction": "descending"},
        ],
        "page_size": 3,
      });

      final response = await http.post(url, headers: header, body: body);
      print('🌟1:${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final RecordAllModel recordAllModel = RecordAllModel.fromJson(json);
        recordList.addAll(recordAllModel.records);
        hasMore = recordAllModel.hasMore;
        startCursor = recordAllModel.nextCursor;
        print('🌟2:$recordList');
        print('🌟3:$hasMore');
        print('🌟4:$startCursor');
      } else {
        throw Exception('⚠️通信失敗です');
        // return [];
      }
      print('🌟while抜ける');
      // print('🤖：${response.body}');
    }
    } catch (e) {
      print('🌟エラー:$e');
      return [];
    }
    // if(response.headers['has_more'] == true)

    // 返ってきたjsonのbodyをMap型に変換する
    // final Map<String, dynamic> json = jsonDecode(response.body);
    // // Map型jsonの中のresults部分をListとして扱うことを明記する
    // final List results = json['results'];
    // // resultsを指定して、その中身を１件ずつモデルに変換し、それをまたリストにする
    // final List<RecordModel> recordModel = results.map((a) {
    //   return RecordModel.fromJson(a);
    // }).toList();
    // return recordModel;

    // final RecordAllModel recordAllModel = RecordAllModel.fromJson(json);
    // return recordAllModel;
    print('🌟7:$recordList');
    return recordList;
  }

  // ---------- 更新 ----------
  Future<int> update(String memo, String id) async {
    Uri url = Uri.parse('https://api.notion.com/v1/pages/$id');
    final body = jsonEncode({
      "properties": {
        "メモ": {
          "rich_text": [
            {
              "text": {"content": memo},
            },
          ],
        },
      },
    });
    final response = await http.patch(url, headers: header, body: body);
    print('🌟編集・更新:${response.body}');
    return response.statusCode;
  }

  // ---------- 削除 ----------
  Future<int> delete(String id) async {
    Uri url = Uri.parse('https://api.notion.com/v1/pages/$id');
    final body = jsonEncode({"in_trash": true});
    final response = await http.patch(url, headers: header, body: body);
    print('🌟削除:${response.body}');
    return response.statusCode;
  }
}
