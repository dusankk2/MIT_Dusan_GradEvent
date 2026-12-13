/// Predlog adrese sa koordinatama iz Geoapify Autocomplete API-ja.
class AddressSuggestion {
  const AddressSuggestion({
    required this.formattedAddress,
    required this.street,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String formattedAddress;
  final String street;
  final String city;
  final double latitude;
  final double longitude;

  factory AddressSuggestion.fromGeoapifyJson(Map<String, dynamic> feature) {
    final properties =
        (feature['properties'] as Map<String, dynamic>?) ?? feature;
    final formatted = (properties['formatted'] ?? '').toString();
    final street =
        (properties['address_line1'] ?? properties['street'] ?? formatted)
            .toString();
    final city =
        (properties['city'] ?? properties['town'] ?? 'Novi Sad').toString();

    return AddressSuggestion(
      formattedAddress: formatted,
      street: street,
      city: city,
      latitude: (properties['lat'] as num?)?.toDouble() ?? 45.2671,
      longitude: (properties['lon'] as num?)?.toDouble() ?? 19.8335,
    );
  }
}
