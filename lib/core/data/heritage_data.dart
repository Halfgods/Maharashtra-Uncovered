import 'package:material_ui/material_ui.dart';
import 'package:maharashtra_uncovered/core/theme/app_theme.dart';

class TimelineEvent {
  const TimelineEvent({
    required this.year,
    required this.title,
    required this.description,
    required this.image,
  });

  final String year;
  final String title;
  final String description;
  final String image;
}

class HeritagePlace {
  const HeritagePlace({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.location,
    required this.category,
    required this.image,
    required this.description,
    this.distance = '',
    this.didYouKnow = '',
    this.archiveImage = '',
    this.thenNow = '',
    this.audioDuration = Duration.zero,
    this.timeline = const [],
    this.facts = const [],
    this.model3dUrl = '',
    this.modelGlbUrl = '',
    this.videoUrl = '',
    this.latitude = 0,
    this.longitude = 0,
  });

  final String id;
  final String name;

  /// Secondary line under the title, e.g. "Mumbai, Maharashtra".
  final String subtitle;

  /// City or district, e.g. "Mumbai".
  final String location;
  final String category;
  final String image;
  final String description;
  final String distance;
  final String didYouKnow;
  final String archiveImage;
  final String thenNow;
  final Duration audioDuration;
  final List<TimelineEvent> timeline;
  final List<String> facts;

  /// Sketchfab embed URL rendered by the hero 3D viewer; empty hides the 3D option.
  final String model3dUrl;

  /// Generated GLB model URL, rendered by model-viewer.
  final String modelGlbUrl;

  /// True when either a Sketchfab embed or a generated GLB is available.
  bool get hasModel3d => model3dUrl.isNotEmpty || modelGlbUrl.isNotEmpty;

  /// YouTube watch URL for the story video; empty hides the video card.
  final String videoUrl;
  final double latitude;
  final double longitude;

  /// "Mumbai • 2.8 km"
  String get locationWithDistance =>
      distance.isEmpty ? location : '$location • $distance';
}

abstract final class Images {
  static const raigadHome = 'assets/images/raigad_home.jpg';
  static const raigadPlateau = 'assets/images/raigad_plateau.jpg';
  static const raigadTowers = 'assets/images/raigad_towers.jpg';
  static const raigadNagarkhana = 'assets/images/raigad_nagarkhana.jpg';
  static const raigadInscription = 'assets/images/raigad_inscription.jpg';
  static const gatewayHero = 'assets/images/gateway_hero.jpg';
  static const gatewayOld = 'assets/images/gateway_old.jpg';
  static const kanheri = 'assets/images/kanheri.jpg';
  static const siddhivinayak = 'assets/images/siddhivinayak.jpg';
  static const bandraFort = 'assets/images/bandra_fort.jpg';
}

const gatewayPlace = HeritagePlace(
  id: 'gateway-of-india',
  name: 'Gateway of India',
  subtitle: 'Mumbai, Maharashtra',
  location: 'Mumbai',
  distance: '2.8 km',
  category: 'Monument',
  image: Images.gatewayHero,
  archiveImage: Images.gatewayOld,
  description: "A majestic monument built to commemorate the visit of King George V and Queen Mary to India in 1911, the Gateway of India stands as a symbol of Mumbai's rich history.",
  didYouKnow: 'The Gateway of India was originally built as a ceremonial arch to welcome King George V and Queen Mary on their 1911 visit — the last British monarchs to rule India.',
  thenNow: 'Then: Built in the Indo-Saracenic style from yellow basalt, the Gateway served as the landing point for British governors and viceroys arriving in Bombay by sea.\n\nNow: It is Mumbai\'s most recognisable landmark, standing on the waterfront of the Arabian Sea next to the Taj Mahal Palace Hotel, surrounded by ferry boats to Elephanta Island and crowds of visitors.',
  audioDuration: Duration(minutes: 2, seconds: 10),
  facts: [
    'Foundation stone laid on 31 March 1911 by George V.',
    'Designed by architect George Wittet.',
    'Opened to the public on 4 December 1924.',
    'Built from yellow basalt brought from nearby quarries.',
  ],
  timeline: [
    TimelineEvent(
      year: '1911',
      title: 'Foundation stone laid',
      description: 'Laid to commemorate the royal visit of King George V and Queen Mary.',
      image: Images.gatewayOld,
    ),
    TimelineEvent(
      year: '1924',
      title: 'Gateway opens',
      description: 'The monument is completed and opened to the public.',
      image: Images.gatewayHero,
    ),
    TimelineEvent(
      year: '1948',
      title: 'Last British troops leave',
      description: 'The First Battalion of the Somerset Light Infantry departs through the Gateway.',
      image: Images.gatewayOld,
    ),
  ],
  model3dUrl: 'https://sketchfab.com/models/c19b1dfd819b42b5b7907f9cc5046fbb/embed?autospin=0.2&autostart=1&preload=1&ui_theme=dark',
  latitude: 18.921984,
  longitude: 72.834654,
);

const raigadPlace = HeritagePlace(
  id: 'raigad-fort',
  name: 'Raigad Fort',
  subtitle: 'The Capital of Swarajya',
  location: 'Raigad',
  distance: '4.5 km',
  category: 'Fort',
  image: Images.raigadNagarkhana,
  archiveImage: Images.raigadHome,
  description: 'Perched on a hilltop in the Sahyadri ranges, Raigad Fort was the capital of Chhatrapati Shivaji Maharaj\'s Swarajya. Its towering bastions, royal courts and granaries still echo with stories of courage and self-rule.',
  didYouKnow: 'Raigad Fort was chosen as the capital of Swarajya in 1674, the year Chhatrapati Shivaji Maharaj was crowned here.',
  thenNow: 'Then: A thriving capital with a royal court, mint, granaries and markets, Raigad was the seat of Maratha power in the 17th century.\n\nNow: The fort is a protected monument and a popular trekking destination, with the Nagarkhana, queen\'s quarters and Shivaji Maharaj\'s samadhi still standing on the plateau.',
  audioDuration: Duration(minutes: 2, seconds: 30),
  timeline: [
    TimelineEvent(
      year: '1656',
      title: 'Construction begins',
      description: 'Construction begins under Chhatrapati Shivaji Maharaj.',
      image: Images.raigadHome,
    ),
    TimelineEvent(
      year: '1674',
      title: 'Coronation of Chhatrapati Shivaji Maharaj',
      description: 'Raigad becomes the capital of Swarajya.',
      image: Images.raigadTowers,
    ),
    TimelineEvent(
      year: '1818',
      title: 'Falls to the British',
      description: 'The fort passes into British hands after a long siege.',
      image: Images.raigadInscription,
    ),
  ],
  facts: [
    'Capital of Swarajya under Chhatrapati Shivaji Maharaj.',
    'Located at an altitude of about 820 metres in the Sahyadris.',
    'The Nagarkhana drum house once announced royal ceremonies.',
    'Chhatrapati Shivaji Maharaj\'s samadhi stands within the fort.',
  ],
  latitude: 18.2345,
  longitude: 73.44,
);

const kanheriPlace = HeritagePlace(
  id: 'kanheri-caves',
  name: 'Kanheri Caves',
  subtitle: 'Mumbai, Maharashtra',
  location: 'Mumbai',
  distance: '1.2 km',
  category: 'Historical Site',
  image: Images.kanheri,
  description: 'Carved into a basalt hill inside Sanjay Gandhi National Park, the Kanheri Caves are a network of rock-cut Buddhist caves, prayer halls and monasteries dating back over 2,000 years.',
  didYouKnow: 'Kanheri has more than 100 caves, cut into the hillside between the 1st century BCE and the 10th century CE. Cave 3 is a large prayer hall supported by massive stone pillars.',
  thenNow: 'Then: A living Buddhist monastic complex on the ancient trade route between ports on the Konkan coast and inland cities.\n\nNow: A protected heritage site inside a national park, reached by a short walk past streams and forest.',
  audioDuration: Duration(minutes: 1, seconds: 45),
  facts: [
    'Over 100 rock-cut caves in a basalt hillside.',
    'Caves date from the 1st century BCE to the 10th century CE.',
    'Located inside Sanjay Gandhi National Park, Borivali.',
  ],
  timeline: [
    TimelineEvent(
      year: '1st c. BCE',
      title: 'First caves carved',
      description: 'Buddhist monks begin excavating caves and prayer halls.',
      image: Images.kanheri,
    ),
    TimelineEvent(
      year: '9th c. CE',
      title: 'Last phase of work',
      description: 'New chambers and Buddha figures are added.',
      image: Images.kanheri,
    ),
  ],
  latitude: 19.2056,
  longitude: 72.8653,
);

const siddhivinayakPlace = HeritagePlace(
  id: 'siddhivinayak-temple',
  name: 'Siddhivinayak Temple',
  subtitle: 'Mumbai, Maharashtra',
  location: 'Mumbai',
  distance: '1.8 km',
  category: 'Temple',
  image: Images.siddhivinayak,
  description: 'One of Mumbai\'s most visited temples, Shree Siddhivinayak is dedicated to Lord Ganesha and was first built in 1801. Its gold-plated dome and entrance draw lakhs of devotees every day.',
  didYouKnow: 'The original 1801 shrine was built by a contractor named Laxman Vithu Patil on land gifted by a local woman, Deubai Patil, who wanted childless couples to be blessed by Lord Ganesha.',
  thenNow: 'Then: A small square shrine with a dome and a single wooden door, built in 1801.\n\nNow: A large temple complex with a gold-plated roof, marble halls and long queues of devotees from across the world.',
  audioDuration: Duration(minutes: 1, seconds: 30),
  facts: [
    'Original shrine built in 1801 in Prabhadevi, Mumbai.',
    'The inner sanctum holds a black-stone idol of Lord Ganesha.',
    'Tuesday is the busiest day of the week for visitors.',
  ],
  timeline: [
    TimelineEvent(
      year: '1801',
      title: 'Original shrine built',
      description:
          'A small temple is raised in Prabhadevi by Laxman Vithu Patil.',
      image: Images.siddhivinayak,
    ),
    TimelineEvent(
      year: '1993',
      title: 'Golden dome',
      description: 'The temple is expanded and its dome is plated with gold.',
      image: Images.siddhivinayak,
    ),
  ],
  latitude: 19.0169,
  longitude: 72.8302,
);

const bandraFortPlace = HeritagePlace(
  id: 'bandra-fort',
  name: 'Bandra Fort',
  subtitle: 'Mumbai, Maharashtra',
  location: 'Mumbai',
  distance: '2.1 km',
  category: 'Fort',
  image: Images.bandraFort,
  description: 'Castella de Aguada, better known as Bandra Fort, is a 17th-century Portuguese fort overlooking the Arabian Sea. Its weathered walls now frame one of Mumbai\'s favourite sunset spots.',
  didYouKnow: 'The Portuguese built Bandra Fort in 1640 as a watchtower to guard the northern approach to Bombay harbour and the Mahim Bay.',
  thenNow: 'Then: A Portuguese coastal watchtower and battery guarding the sea route into Mahim Bay.\n\nNow: A public heritage promenade adjoining the Bandra–Worli Sea Link, popular for evening walks and views of the sea.',
  audioDuration: Duration(minutes: 1, seconds: 20),
  facts: [
    'Built by the Portuguese in 1640.',
    'Original name: Castella de Aguada.',
    'Looks out over Mahim Bay and the Bandra–Worli Sea Link.',
  ],
  timeline: [
    TimelineEvent(
      year: '1640',
      title: 'Portuguese fort built',
      description: 'A watchtower is raised on the rocky point at Bandra.',
      image: Images.bandraFort,
    ),
    TimelineEvent(
      year: '1739',
      title: 'Maratha control',
      description:
          'The fort passes into Maratha hands after the Portuguese leave.',
      image: Images.bandraFort,
    ),
  ],
  latitude: 19.0436,
  longitude: 72.8178,
);

const hiddenPlaces = [kanheriPlace, siddhivinayakPlace, bandraFortPlace];

const mapPlaces = [
  raigadPlace,
  gatewayPlace,
  kanheriPlace,
  siddhivinayakPlace,
  bandraFortPlace,
];

IconData iconForCategory(String category) => switch (category) {
  'Fort' => Icons.fort_rounded,
  'Temple' => Icons.temple_hindu_rounded,
  'Monument' => Icons.account_balance_rounded,
  'Historical Site' => Icons.museum_rounded,
  'Heritage' => Icons.account_balance_rounded,
  'Culture' => Icons.palette_rounded,
  _ => Icons.place_rounded,
};

String iconAssetForCategory(String category) => switch (category) {
  'Fort' => 'assets/icons/map_fort.png',
  'Temple' => 'assets/icons/map_temple.png',
  'Culture' => 'assets/icons/map_culture.png',
  'Heritage' => 'assets/icons/map_heritage.png',
  _ => 'assets/icons/map_place.png',
};

Color colorForCategory(String category) => switch (category) {
  'Fort' => AppColors.maroon,
  'Temple' => AppColors.gold,
  'Monument' => AppColors.purple,
  'Historical Site' => AppColors.green,
  'Heritage' => AppColors.purple,
  'Culture' => AppColors.gold,
  _ => AppColors.maroon,
};
