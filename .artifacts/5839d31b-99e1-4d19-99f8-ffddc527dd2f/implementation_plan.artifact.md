# 実装計画 - 実戦履歴の編集機能の実装

履歴画面から詳細を確認した際に、収支（投資・回収）やメモを修正できる機能を実装します。

## ユーザーによる確認が必要な事項

> [!IMPORTANT]
> - 実戦結果画面 (`GameResultPage`) の右上に編集アイコンを追加します。
> - 編集は「投資」「回収」「メモ」の3項目に限定します（回転数やボーナス回数は履歴の整合性を保つため、今回は対象外とします）。
> - 修正内容は即座にデータベースへ反映されます。

## 変更内容の提案

### データベース管理の拡張

#### [MODIFY] [database_helper.dart](file:///C:/dev/projects/peka_note/lib/services/database_helper.dart)
- 既存のデータを更新するための `updateGame(GameInfo game)` メソッドを追加します。

### 実戦結果画面の改善

#### [MODIFY] [game_result_page.dart](file:///C:/dev/projects/peka_note/lib/pages/game_result_page.dart)
- `AppBar` に編集用のアクションボタン（鉛筆アイコン）を追加します。
- 編集ボタン押下時に、現在の収支とメモを修正できるダイアログまたはボトムシートを表示します。
- 保存時に `DatabaseHelper.instance.updateGame` を呼び出し、`setState` で画面表示を更新します。

### 履歴一覧画面の連動

#### [MODIFY] [history_list_page.dart](file:///C:/dev/projects/peka_note/lib/pages/history_list_page.dart)
- 詳細画面から戻ってきた際に、リストの内容を最新の状態に更新（`_refreshGames`）するように修正します。

## 検証計画

### 手動検証
1. 「実戦履歴」から過去のデータを選択して詳細画面を開く。
2. 右上の編集ボタンを押し、投資額や回収額を変更して保存する。
3. 詳細画面の表示が即座に更新されることを確認する。
4. 履歴一覧に戻った際、変更した収支がリストにも反映されていることを確認する。
