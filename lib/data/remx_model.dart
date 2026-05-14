import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum RemXType { oneTime, daily, weekly, interval }

enum RemXStatus { pending, fired, cancelled }

class RemXModel extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? body;

  @HiveField(3)
  int typeIndex;

  @HiveField(4)
  DateTime? scheduledAt;

  // Stored as hour * 60 + minute; null when not applicable.
  @HiveField(5)
  int? timeOfDayMinutes;

  @HiveField(6)
  List<int>? weekdays;

  @HiveField(7)
  int? intervalMinutes;

  @HiveField(8)
  bool enabled;

  @HiveField(9)
  int statusIndex;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime? lastFiredAt;

  RemXModel({
    required this.id,
    required this.title,
    this.body,
    required RemXType type,
    this.scheduledAt,
    TimeOfDay? timeOfDay,
    this.weekdays,
    this.intervalMinutes,
    this.enabled = true,
    RemXStatus status = RemXStatus.pending,
    required this.createdAt,
    this.lastFiredAt,
  })  : typeIndex = type.index,
        statusIndex = status.index,
        timeOfDayMinutes = timeOfDay == null
            ? null
            : timeOfDay.hour * 60 + timeOfDay.minute;

  RemXType get type => RemXType.values[typeIndex];
  set type(RemXType v) => typeIndex = v.index;

  RemXStatus get status => RemXStatus.values[statusIndex];
  set status(RemXStatus v) => statusIndex = v.index;

  TimeOfDay? get timeOfDay {
    if (timeOfDayMinutes == null) return null;
    return TimeOfDay(
      hour: timeOfDayMinutes! ~/ 60,
      minute: timeOfDayMinutes! % 60,
    );
  }

  set timeOfDay(TimeOfDay? v) =>
      timeOfDayMinutes = v == null ? null : v.hour * 60 + v.minute;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'timeOfDayMinutes': timeOfDayMinutes,
        'weekdays': weekdays,
        'intervalMinutes': intervalMinutes,
        'enabled': enabled,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'lastFiredAt': lastFiredAt?.toIso8601String(),
      };

  factory RemXModel.fromJson(Map<String, dynamic> json) => RemXModel(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String?,
        type: RemXType.values.byName(json['type'] as String),
        scheduledAt: json['scheduledAt'] == null
            ? null
            : DateTime.parse(json['scheduledAt'] as String),
        timeOfDay: json['timeOfDayMinutes'] == null
            ? null
            : TimeOfDay(
                hour: (json['timeOfDayMinutes'] as int) ~/ 60,
                minute: (json['timeOfDayMinutes'] as int) % 60,
              ),
        weekdays: (json['weekdays'] as List<dynamic>?)
            ?.map((e) => e as int)
            .toList(),
        intervalMinutes: json['intervalMinutes'] as int?,
        enabled: json['enabled'] as bool,
        status: RemXStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        lastFiredAt: json['lastFiredAt'] == null
            ? null
            : DateTime.parse(json['lastFiredAt'] as String),
      );
}

class RemXModelAdapter extends TypeAdapter<RemXModel> {
  @override
  final int typeId = 0;

  @override
  RemXModel read(BinaryReader reader) {
    final id = reader.readInt();
    final title = reader.readString();
    final body = reader.read() as String?;
    final typeIndex = reader.readInt();
    final scheduledAt = reader.read() as DateTime?;
    final timeOfDayMinutes = reader.read() as int?;
    final weekdays = (reader.read() as List?)?.cast<int>();
    final intervalMinutes = reader.read() as int?;
    final enabled = reader.readBool();
    final statusIndex = reader.readInt();
    final createdAt = reader.read() as DateTime;
    final lastFiredAt = reader.read() as DateTime?;

    final m = RemXModel(
      id: id,
      title: title,
      body: body,
      type: RemXType.values[typeIndex],
      scheduledAt: scheduledAt,
      weekdays: weekdays,
      intervalMinutes: intervalMinutes,
      enabled: enabled,
      status: RemXStatus.values[statusIndex],
      createdAt: createdAt,
      lastFiredAt: lastFiredAt,
    );
    m.timeOfDayMinutes = timeOfDayMinutes;
    return m;
  }

  @override
  void write(BinaryWriter writer, RemXModel obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.title);
    writer.write(obj.body);
    writer.writeInt(obj.typeIndex);
    writer.write(obj.scheduledAt);
    writer.write(obj.timeOfDayMinutes);
    writer.write(obj.weekdays);
    writer.write(obj.intervalMinutes);
    writer.writeBool(obj.enabled);
    writer.writeInt(obj.statusIndex);
    writer.write(obj.createdAt);
    writer.write(obj.lastFiredAt);
  }
}
