List<Map<String, dynamic>> getCustomDiningPlaces(String localeCode) {
  final isArabic = localeCode == 'ar';

  return [
    {
      'id': 'qiddiya_upper_plateau_restaurant',
      'name': isArabic ? 'مطعم الهضبة العليا' : 'Upper Plateau Restaurant',
      'nameAr': 'مطعم الهضبة العليا',
      'slogan': isArabic ? 'عندما تلامس القدية السماء.' : 'When Qiddiya touches the sky.',
      'sloganAr': 'عندما تلامس القدية السماء.',
      'description': 'At the highest peaks of Qiddiya, where the city lights meet the horizon, and luxury blends with breathtaking views, a new dining experience begins at Upper Plateau Restaurant. Panoramic views, elegant atmosphere, and unforgettable sunsets… because some places are not just visited, they are experienced.',
      'descriptionAr': 'في أعلى قمم القدية، حيث تمتد الأضواء إلى الأفق، ويمتزج الهدوء بعظمة المشهد، تأتيك تجربة استثنائية من مطعم الهضبة العليا. إطلالة بانورامية، أجواء فاخرة، وغروب لا يُنسى… لأن بعض الأماكن لا تُشاهد فقط، بل تُعاش.',
      'assetImage': 'assets/Qiddiya Upper Plateau.png',
      'primaryType': 'restaurant',
      'types': ['restaurant'],
      'address': isArabic ? 'عندما تلامس القدية السماء.' : 'When Qiddiya touches the sky.',
      'isCustomDining': true,
    },
    {
      'id': 'qiddiya_speed_cafe',
      'name': isArabic ? 'مقهى السرعة' : 'Speed Café',
      'nameAr': 'مقهى السرعة',
      'slogan': isArabic ? 'حين تتحول السرعة إلى شعور.' : 'Where speed becomes a feeling.',
      'sloganAr': 'حين تتحول السرعة إلى شعور.',
      'description': 'Beside the roar of engines, and under the lights of Speed Park, a new experience comes to life for those who love adrenaline and atmosphere. Speed Café is more than coffee, it’s a front-row seat to the energy of the race. Signature drinks, racing vibes, and unforgettable nights… where every cup comes with a pulse of speed.',
      'descriptionAr': 'بجانب أصوات المحركات، وعلى امتداد أضواء Speed Park، يولد مكان صُمم لعشاق الأدرينالين والهدوء معًا. مقهى السرعة ليس مجرد قهوة، بل تجربة تعيش فيها نبض السباق بإطلالة مباشرة على الحلبة وأجواء لا تنام. قهوتك… على وقع السرعة.',
      'assetImage': 'assets/Speed Café.png',
      'primaryType': 'cafe',
      'types': ['cafe'],
      'address': isArabic ? 'حين تتحول السرعة إلى شعور.' : 'Where speed becomes a feeling.',
      'isCustomDining': true,
    },
  ];
}

List<Map<String, dynamic>> searchCustomDiningPlaces(String query, String localeCode) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return [];

  final places = getCustomDiningPlaces(localeCode);
  final matches = <Map<String, dynamic>>[];

  for (final place in places) {
    final haystack = [
      place['name'],
      place['nameAr'],
      place['slogan'],
      place['sloganAr'],
      place['description'],
      place['descriptionAr'],
      place['address'],
    ].whereType<String>().join(' ').toLowerCase();

    if (haystack.contains(normalized)) {
      matches.add(place);
    }
  }

  return matches;
}
