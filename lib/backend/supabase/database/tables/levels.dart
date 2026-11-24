import '../database.dart';

class LevelsTable extends SupabaseTable<LevelsRow> {
  @override
  String get tableName => 'levels';

  @override
  LevelsRow createRow(Map<String, dynamic> data) => LevelsRow(data);
}

class LevelsRow extends SupabaseDataRow {
  LevelsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => LevelsTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  DateTime? get updatedAt => getField<DateTime>('updated_at');
  set updatedAt(DateTime? value) => setField<DateTime>('updated_at', value);

  String get name => getField<String>('name') ?? '';
  set name(String value) => setField<String>('name', value);

  int get minPoints => getField<int>('min_points') ?? 0;
  set minPoints(int value) => setField<int>('min_points', value);

  int? get maxPoints => getField<int>('max_points');
  set maxPoints(int? value) => setField<int>('max_points', value);

  String get tooltipDescription =>
      getField<String>('tooltip_description') ?? '';
  set tooltipDescription(String value) =>
      setField<String>('tooltip_description', value);

  String? get badgeIcon => getField<String>('badge_icon');
  set badgeIcon(String? value) => setField<String>('badge_icon', value);

  String? get colorHex => getField<String>('color_hex');
  set colorHex(String? value) => setField<String>('color_hex', value);

  int get sortOrder => getField<int>('sort_order') ?? 0;
  set sortOrder(int value) => setField<int>('sort_order', value);
}
