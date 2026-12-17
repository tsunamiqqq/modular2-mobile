class Geo {
  const Geo({
    required this.lat,
    required this.lng,
  });

  final String lat;
  final String lng;

  bool get hasCoordinates => lat.trim().isNotEmpty && lng.trim().isNotEmpty;

  String get formattedCoordinates =>
      hasCoordinates ? '$lat, $lng' : 'Не вказано';

  factory Geo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const Geo(lat: '', lng: '');
    }
    return Geo(
      lat: _readString(json['lat']),
      lng: _readString(json['lng']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Geo && other.lat == lat && other.lng == lng;
  }

  @override
  int get hashCode => Object.hash(lat, lng);
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    this.geo,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo? geo;

  String? get lat => geo != null && geo!.lat.isNotEmpty ? geo!.lat : null;

  String? get lng => geo != null && geo!.lng.isNotEmpty ? geo!.lng : null;

  String get formattedAddress {
    final parts = [city, street, suite, zipcode]
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'Адресу не вказано';
    }
    return parts.join(', ');
  }

  factory Address.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const Address(
        street: '',
        suite: '',
        city: '',
        zipcode: '',
      );
    }
    Geo? parsedGeo;
    final rawGeo = json['geo'];
    if (rawGeo is Map) {
      final candidate = Geo.fromJson(Map<String, dynamic>.from(rawGeo));
      if (candidate.hasCoordinates) {
        parsedGeo = candidate;
      }
    } else if (json.containsKey('lat') || json.containsKey('lng')) {
      final candidate = Geo(
        lat: _readString(json['lat']),
        lng: _readString(json['lng']),
      );
      if (candidate.hasCoordinates) {
        parsedGeo = candidate;
      }
    }
    return Address(
      street: _readString(json['street']),
      suite: _readString(json['suite']),
      city: _readString(json['city']),
      zipcode: _readString(json['zipcode']),
      geo: parsedGeo,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'street': street,
      'suite': suite,
      'city': city,
      'zipcode': zipcode,
    };
    if (geo != null) {
      data['geo'] = geo!.toJson();
    }
    return data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Address &&
        other.street == street &&
        other.suite == suite &&
        other.city == city &&
        other.zipcode == zipcode &&
        other.geo == geo;
  }

  @override
  int get hashCode => Object.hash(street, suite, city, zipcode, geo);
}

class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.companyName,
    required this.address,
    this.companyCatchPhrase = '',
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final String companyName;
  final String companyCatchPhrase;
  final Address address;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    if (words.length == 1 && words[0].isNotEmpty) {
      final word = words[0];
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word[0].toUpperCase();
    }
    final cleanUsername = username.trim();
    if (cleanUsername.isNotEmpty) {
      return cleanUsername[0].toUpperCase();
    }
    return '?';
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final rawAddress = json['address'];
    final addressMap =
        rawAddress is Map ? Map<String, dynamic>.from(rawAddress) : null;

    final rawCompany = json['company'];
    String parsedCompanyName = '';
    String parsedCatchPhrase = '';
    if (rawCompany is Map) {
      final companyMap = Map<String, dynamic>.from(rawCompany);
      parsedCompanyName = _readString(companyMap['name']);
      parsedCatchPhrase = _readString(companyMap['catchPhrase']);
    } else if (json['companyName'] != null) {
      parsedCompanyName = _readString(json['companyName']);
    }

    return User(
      id: _readInt(json['id']),
      name: _readString(json['name'], fallback: 'Без імені'),
      username: _readString(json['username']),
      email: _readString(json['email']),
      phone: _readString(json['phone']),
      website: _readString(json['website']),
      companyName: parsedCompanyName,
      companyCatchPhrase: parsedCatchPhrase,
      address: Address.fromJson(addressMap),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'website': website,
      'company': {
        'name': companyName,
        'catchPhrase': companyCatchPhrase,
      },
      'address': address.toJson(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is User &&
        other.id == id &&
        other.name == name &&
        other.username == username &&
        other.email == email &&
        other.phone == phone &&
        other.website == website &&
        other.companyName == companyName &&
        other.companyCatchPhrase == companyCatchPhrase &&
        other.address == address;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        username,
        email,
        phone,
        website,
        companyName,
        companyCatchPhrase,
        address,
      );
}

String _readString(Object? value, {String fallback = ''}) {
  if (value == null) {
    return fallback;
  }
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

int _readInt(Object? value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value.trim()) ?? fallback;
  }
  return fallback;
}
