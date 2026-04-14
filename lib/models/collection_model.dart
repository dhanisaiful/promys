import 'package:hive_ce/hive.dart';

part 'collection_model.g.dart';

@HiveType(typeId: 1)
class CollectionModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  int colorValue;

  CollectionModel({
    required this.title,
    required this.description,
    required this.colorValue,
  });
}