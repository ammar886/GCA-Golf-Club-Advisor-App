import '../database.dart';

class UserFcmTokensTable extends SupabaseTable<UserFcmTokensRow> {
  @override
  String get tableName => 'user_fcm_tokens';

  @override
  UserFcmTokensRow createRow(Map<String, dynamic> data) =>
      UserFcmTokensRow(data);
}

class UserFcmTokensRow extends SupabaseDataRow {
  UserFcmTokensRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => UserFcmTokensTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  String get userId => getField<String>('user_id')!;
  set userId(String value) => setField<String>('user_id', value);

  String get token => getField<String>('token')!;
  set token(String value) => setField<String>('token', value);

  String? get platform => getField<String>('platform');
  set platform(String? value) => setField<String>('platform', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  DateTime? get updatedAt => getField<DateTime>('updated_at');
  set updatedAt(DateTime? value) => setField<DateTime>('updated_at', value);
}
