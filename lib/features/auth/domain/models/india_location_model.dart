class StateLocation {
  final String name;
  final String type; // 'state' or 'union_territory'
  final List<String> districts;

  const StateLocation({
    required this.name,
    required this.type,
    required this.districts,
  });

  factory StateLocation.fromJson(Map<String, dynamic> json) {
    return StateLocation(
      name: json['name'] as String,
      type: json['type'] as String,
      districts: (json['districts'] as List<dynamic>)
          .map((e) => e.toString())
          .toList()..sort(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'districts': districts,
    };
  }
}

class IndiaLocationData {
  final String country;
  final String lastUpdated;
  final String source;
  final List<StateLocation> states;

  const IndiaLocationData({
    required this.country,
    required this.lastUpdated,
    required this.source,
    required this.states,
  });

  factory IndiaLocationData.fromJson(Map<String, dynamic> json) {
    final rawStates = (json['states'] as List<dynamic>)
        .map((e) => StateLocation.fromJson(e as Map<String, dynamic>))
        .toList();
    rawStates.sort((a, b) => a.name.compareTo(b.name));

    return IndiaLocationData(
      country: json['country'] as String? ?? 'India',
      lastUpdated: json['lastUpdated'] as String? ?? '',
      source: json['source'] as String? ?? '',
      states: rawStates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'country': country,
      'lastUpdated': lastUpdated,
      'source': source,
      'states': states.map((s) => s.toJson()).toList(),
    };
  }
}
