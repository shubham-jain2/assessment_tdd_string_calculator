import 'package:equatable/equatable.dart';

/// Example Item Model - Modify based on API response during the challenge
class ItemModel extends Equatable {
  final int? id;
  final int? remoteId;
  final String title;
  final String? description;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isSynced;

  const ItemModel({
    this.id,
    this.remoteId,
    required this.title,
    this.description,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.isSynced = false,
  });

  /// Create from JSON (API response)
  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      remoteId: json['id'] as int?,
      title: json['title'] as String? ?? '',
      description: json['body'] as String? ?? json['description'] as String?,
      imageUrl: json['image_url'] as String? ?? json['thumbnailUrl'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  /// Convert to JSON (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': remoteId,
      'title': title,
      'body': description,
      'image_url': imageUrl,
    };
  }

  /// Create from database map
  factory ItemModel.fromDatabase(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'] as int?,
      remoteId: map['remote_id'] as int?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at']) : null,
      isSynced: (map['is_synced'] as int?) == 1,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toDatabase() {
    return {
      if (id != null) 'id': id,
      'remote_id': remoteId,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  /// Create a copy with modified fields
  ItemModel copyWith({
    int? id,
    int? remoteId,
    String? title,
    String? description,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return ItemModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  List<Object?> get props => [id, remoteId, title, description, imageUrl, createdAt, updatedAt, isSynced];
}
