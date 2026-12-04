class RecordAllModel{
  final bool hasMore;
  final String? nextCursor;
  final List<RecordModel> records;

  RecordAllModel({
    required this.hasMore,
    this.nextCursor,
    required this.records
  });

  factory RecordAllModel.fromJson(Map<String, dynamic> json){
    final List results = json['results'];
    final List<RecordModel> records = results.map((e) {
      return RecordModel.fromJson(e);
    },).toList();
    return RecordAllModel(
      hasMore: json['has_more'], 
      nextCursor: json['next_cursor'],
      records: records
      );
  }



}



class RecordModel {
  final String? id;
  final int steps;
  final int stepGoal;
  final bool isGoalAchieved;
  final String dateTime;
  final String memo;

  RecordModel({
    this.id,
    required this.steps,
    required this.stepGoal,
    required this.isGoalAchieved,
    required this.dateTime,
    required this.memo,
  });

  // ---------- モデル　→ Jsonで使うMap型に変換する ----------
  Map<String, dynamic> toJson() {
    return {
      '歩数': {'number': steps},
      '目標達成': {'checkbox': isGoalAchieved},
      '目標歩数': {'number': stepGoal},
      'メモ': {
        'rich_text': [
          {
            'text': {'content': memo},
          },
        ],
      },
      "保存日時": {
        "title": [
          {
            "text": {"content": dateTime},
          },
        ],
      },
    };
  }

  // ---------- Json →　モデルに変換する ----------
  factory RecordModel.fromJson(Map<String, dynamic> json) {
    return RecordModel(
      // Mapはキー、Listはindexを書くことで指定できる
      id:json['id'],
      steps: json['properties']['歩数']['number'],
      stepGoal: json['properties']['目標歩数']['number'],
      isGoalAchieved: json['properties']['目標達成']['checkbox'],
      dateTime: json['properties']['保存日時']['title'][0]['text']['content'],
      memo: json['properties']['メモ']['rich_text'][0]['text']['content'],
    );
  }
}
