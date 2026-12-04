import 'package:flutter/material.dart';
import 'package:steps_app/controller/history_controller.dart';
import 'package:steps_app/screen/edit_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.title});
  final String title;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final historyController = HistoryController();

  Future? record;

  @override
  void initState() {
    super.initState();
    record = historyController.showRecord();
    print('🌟6:$record');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title, style: TextStyle(color: Colors.white)),
      ),
      body: FutureBuilder(
        future: record,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else {
            final recordList = historyController.recordList;
            // final recordList = record ?? [];
            if (recordList.isEmpty) {
              return Center(child: Text('保存されたデータがないか、\nデータの取得に失敗しました。'));
            } else {
              // ----- 履歴を一覧にして表示 -----
              return ListView.builder(
                itemCount: recordList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () async{
                      // 👀
                      if(recordList[index].id == null) return;
                      bool? isDelete = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                          // 👀
                              EditScreen(record: recordList[index]),
                        ),
                      );
                      // 削除実行後、この画面に戻ってきたとき
                      if (isDelete == true) {
                        await historyController.showRecord();
                        setState(() {
                          recordList;
                        });
                      } else {
                        // appBarの戻るボタンなどで戻ってきたとき
                        return;
                      }
                    },
                    child: Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18.0, 8.0, 0, 0),
                            child: Text(recordList[index].dateTime),
                          ),
                          ListTile(
                            title: Text(
                              '${recordList[index].steps} 歩 / 目標歩数：${recordList[index].stepGoal}歩',
                            ),
                            subtitle: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('メモ：'),
                                Text(recordList[index].memo),
                              ],
                            ),
                            leading: check(recordList[index].isGoalAchieved),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          }
        },
      ),
    );
  }

  Widget check(bool isGoalAchieved) {
    if (isGoalAchieved) {
      return Icon(Icons.circle, color: Colors.green);
    } else {
      return Icon(Icons.circle, color: Colors.grey);
    }
  }
}
