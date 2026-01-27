import 'package:equatable/equatable.dart';

/// User Model - Modify based on API response during the challenge
class UserModel extends Equatable {
  final int? id;
  final int? remoteId;
  final String name;
  final String? email;
  final String? phone;
  final String? username;
  final String? website;
  final AddressModel? address;
  final CompanyModel? company;

  const UserModel({
    this.id,
    this.remoteId,
    required this.name,
    this.email,
    this.phone,
    this.username,
    this.website,
    this.address,
    this.company,
  });

  /// Create from JSON (API response)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      remoteId: json['id'] as int?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      username: json['username'] as String?,
      website: json['website'] as String?,
      address: json['address'] != null ? AddressModel.fromJson(json['address']) : null,
      company: json['company'] != null ? CompanyModel.fromJson(json['company']) : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': remoteId,
      'name': name,
      'email': email,
      'phone': phone,
      'username': username,
      'website': website,
      'address': address?.toJson(),
      'company': company?.toJson(),
    };
  }

  /// Create from database map
  factory UserModel.fromDatabase(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      remoteId: map['remote_id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String?,
      phone: map['phone'] as String?,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toDatabase() {
    return {
      if (id != null) 'id': id,
      'remote_id': remoteId,
      'name': name,
      'email': email,
      'phone': phone,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    int? remoteId,
    String? name,
    String? email,
    String? phone,
    String? username,
    String? website,
    AddressModel? address,
    CompanyModel? company,
  }) {
    return UserModel(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      username: username ?? this.username,
      website: website ?? this.website,
      address: address ?? this.address,
      company: company ?? this.company,
    );
  }

  @override
  List<Object?> get props => [id, remoteId, name, email, phone, username, website, address, company];
}

/// Address Model
class AddressModel extends Equatable {
  final String? street;
  final String? suite;
  final String? city;
  final String? zipcode;
  final GeoModel? geo;

  const AddressModel({
    this.street,
    this.suite,
    this.city,
    this.zipcode,
    this.geo,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      street: json['street'] as String?,
      suite: json['suite'] as String?,
      city: json['city'] as String?,
      zipcode: json['zipcode'] as String?,
      geo: json['geo'] != null ? GeoModel.fromJson(json['geo']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'suite': suite,
      'city': city,
      'zipcode': zipcode,
      'geo': geo?.toJson(),
    };
  }

  String get fullAddress => [street, suite, city, zipcode].where((e) => e != null && e.isNotEmpty).join(', ');

  @override
  List<Object?> get props => [street, suite, city, zipcode, geo];
}

/// Geo Location Model
class GeoModel extends Equatable {
  final String? lat;
  final String? lng;

  const GeoModel({this.lat, this.lng});

  factory GeoModel.fromJson(Map<String, dynamic> json) {
    return GeoModel(
      lat: json['lat'] as String?,
      lng: json['lng'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};

  @override
  List<Object?> get props => [lat, lng];
}

/// Company Model
class CompanyModel extends Equatable {
  final String? name;
  final String? catchPhrase;
  final String? bs;

  const CompanyModel({this.name, this.catchPhrase, this.bs});

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      name: json['name'] as String?,
      catchPhrase: json['catchPhrase'] as String?,
      bs: json['bs'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'catchPhrase': catchPhrase, 'bs': bs};

  @override
  List<Object?> get props => [name, catchPhrase, bs];
}
