import 'package:flutter/material.dart';
import 'package:steps_app/controller/edit_controller.dart';
import 'package:steps_app/domain/record_model.dart';

class EditScreen extends StatefulWidget {
  const EditScreen({super.key, required this.record});
  final RecordModel record;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final editController = EditController();
  late final _editMemoController = TextEditingController(
    text: widget.record.memo,
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text('編集・削除', style: TextStyle(color: Colors.white)),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                fontStyle(widget.record.dateTime),
                fontStyle('歩数：${widget.record.steps}歩'),
                fontStyle('目標歩数：${widget.record.stepGoal}歩'),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: TextField(
                    controller: _editMemoController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                    maxLines: 10,
                    keyboardType: TextInputType.multiline,
                  ),
                ),
                // ---------- 編集ボタン ----------
                Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: ElevatedButton(
                    onPressed: () async {
                      final int status = await editController.update(
                        _editMemoController.text,
                        widget.record.id!,
                      );
                  
                      if (!context.mounted) return;
                      if (status == 200) {
                        Navigator.of(context).pop(true);
                      } else {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('更新に失敗しました')));
                      }
                    },
                    child: Text('更新する'),
                  ),
                ),
                // ---------- 削除ボタン ----------
                ElevatedButton(
                  onPressed: () {
                    // ----- ダイアログを表示する -----
                    showDialog(
                      // どこで呼び出すかのcontext
                      context: context,
                      // このダイアログ自体のcontextのこと（引数）
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: Text('本当に削除しますか'),
                          content: Text('このデータを保存リストから削除しても良いですか？'),
                          actions: [
                            TextButton(
                              child: Text('Cancel'),
                              onPressed: () => Navigator.pop(context),
                            ),
                            TextButton(
                              child: Text('OK'),
                              onPressed: () async {
                                final int status = await editController.delete(
                                  widget.record.id!,
                                );
                                if (!context.mounted) return;
                                if (status == 200) {
                                  // ----- ２画面遷移したいからpopを2回行う -----
                                  // まずはダイアログを閉じる
                                  Navigator.of(context).pop();
                                  // 編集・削除画面を閉じる（この時にtrueを返す）
                                  Navigator.of(context).pop(true);
                                } else {
                                  // ダイアログを閉じる
                                  Navigator.of(dialogContext).pop();
                                  // スナックバーを表示する
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('削除に失敗しました')),
                                  );
                                }
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                  child: Text('削除する'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget fontStyle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(
        text,
        style: TextStyle(fontSize: 17, color: Color.fromRGBO(70, 75, 70, 1)),
      ),
    );
  }

  @override
  void dispose() {
    _editMemoController.dispose();
    super.dispose();
  }
}
