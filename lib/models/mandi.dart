class Mandi {
  final String id;
  final String name;
  final String city;
  final String mainCrop;
  final String phone;
  final double ratePerMaund;
  final double lat;
  final double lng;
  final bool openNow;

  const Mandi({
    required this.id,
    required this.name,
    required this.city,
    required this.mainCrop,
    required this.phone,
    required this.ratePerMaund,
    required this.lat,
    required this.lng,
    required this.openNow,
  });

  // The API may send numbers as numbers or as text, so read both safely.
  static double _num(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse('$value') ?? 0;
  }

  // JSON (Map) from the API -> Dart object
  factory Mandi.fromJson(Map<String, dynamic> json) {
    return Mandi(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? 'Unnamed mandi'}',
      city: '${json['city'] ?? '-'}',
      mainCrop: '${json['mainCrop'] ?? 'Wheat'}',
      phone: '${json['phone'] ?? '-'}',
      ratePerMaund: _num(json['ratePerMaund']),
      lat: _num(json['lat']),
      lng: _num(json['lng']),
      openNow: json['openNow'] == true || json['openNow'] == 'true',
    );
  }

  // Dart object -> JSON (Map) for POST and PUT. The id is made by the server.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'city': city,
      'mainCrop': mainCrop,
      'phone': phone,
      'ratePerMaund': ratePerMaund,
      'openNow': openNow,
      'lat': lat,
      'lng': lng,
    };
  }
}
