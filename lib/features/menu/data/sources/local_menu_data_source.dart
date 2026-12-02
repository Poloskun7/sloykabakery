import 'package:hive/hive.dart';
import 'package:sloykabakery/features/menu/domain/menu_data.dart';

class LocalMenuDataSource {
  final Box<MenuData> _box;

  LocalMenuDataSource(this._box);

  Future<void> saveMenuData(MenuData data) async {
    await _box.put('menu', data); // save by key
  }

  Future<MenuData?> getMenuData() async {
    return _box.get('menu'); // get by key
  }
}
