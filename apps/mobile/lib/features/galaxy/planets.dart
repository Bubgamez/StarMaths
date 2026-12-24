import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';

/// A planet the ship can travel to. Later this comes from content/planets.yaml.
///
/// Swedish names follow the app simulation and are not final yet.
class Planet {
  const Planet({
    required this.id,
    required this.name,
    required this.topicLabel,
    required this.symbol,
    required this.color,
    required this.dark,
    required this.globe,
    required this.guard,
    required this.guardArt,
    required this.robot,
    required this.props,
    required this.facts,
    this.topic,
    this.subscription = false,
  });

  final String id;
  final String name;

  /// The maths the planet practises, or null while it has no generator yet.
  final Topic? topic;
  final String topicLabel;
  final String symbol;
  final Color color;
  final Color dark;

  /// Planet image from the art pack.
  final String globe;
  final String guard;
  final String guardArt;

  /// Name of the robot companion hidden on the planet.
  final String robot;

  /// Decorations on the surface; the robot hides behind one of them.
  final List<String> props;

  /// Things the guard tells the child.
  final List<String> facts;
  final bool subscription;

  bool get playable => topic != null;
}

const planets = [
  Planet(
    id: 'add',
    name: 'Plusplaneten',
    topic: Topic.add,
    topicLabel: 'Plus',
    symbol: '+',
    color: Color(0xFF39D98A),
    dark: Color(0xFF1E8F5E),
    globe: Art.pltPlusPrimeGlobe,
    guard: 'Pip',
    guardArt: Art.chrGuardPipHappy,
    robot: 'Pling',
    props: [
      Art.envAsteroid1,
      Art.envAsteroid2,
      Art.envAsteroid3,
      Art.envAsteroid4,
    ],
    facts: [
      'Plus betyder att man lägger ihop. 3 + 4 är lika mycket som 4 + 3. '
          'Ordningen spelar ingen roll!',
      'Tiokompisar är två tal som blir 10 tillsammans, som 7 och 3.',
      'Lägger du till 0 blir talet precis som förut.',
    ],
  ),
  Planet(
    id: 'sub',
    name: 'Minusmånen',
    topic: Topic.subtract,
    topicLabel: 'Minus',
    symbol: '−',
    color: Color(0xFF4D8DFF),
    dark: Color(0xFF2A5CC9),
    globe: Art.pltMinusMoonGlobe,
    guard: 'Dash',
    guardArt: Art.chrGuardDashHappy,
    robot: 'Mutter',
    props: [
      Art.envRegionIceDeco1,
      Art.envRegionIceDeco2,
      Art.envRegionIceDeco3,
      Art.envRegionIceDeco4,
    ],
    facts: [
      'Minus betyder att man tar bort. Du kan också tänka: '
          'hur långt är det mellan talen?',
      'Tar du bort 0 blir talet precis som förut.',
      'Du kan kolla minus med plus: 9 − 4 = 5, för 5 + 4 = 9.',
    ],
  ),
  Planet(
    id: 'mul',
    name: 'Gångertitanen',
    topic: Topic.multiply,
    topicLabel: 'Gånger',
    symbol: '×',
    color: Color(0xFFFF8A3D),
    dark: Color(0xFFC25A16),
    globe: Art.pltTimesTitanGlobe,
    guard: 'Tork',
    guardArt: Art.chrGuardTorkHappy,
    robot: 'Kuggis',
    props: [
      Art.envRegionLavaDeco1,
      Art.envRegionLavaDeco2,
      Art.envRegionLavaDeco3,
      Art.envRegionLavaDeco4,
    ],
    facts: [
      'Gånger är snabb plus. 3 × 4 är samma sak som 4 + 4 + 4.',
      'Allt gånger 0 blir 0, och allt gånger 1 blir sig självt.',
      '3 × 4 och 4 × 3 blir lika mycket: 12.',
    ],
  ),
  Planet(
    id: 'div',
    name: 'Divida',
    topic: Topic.divide,
    topicLabel: 'Delat',
    symbol: '÷',
    color: Color(0xFFB07CFF),
    dark: Color(0xFF7A45D6),
    globe: Art.pltDividaGlobe,
    guard: 'Vida',
    guardArt: Art.chrGuardVidaHappy,
    robot: 'Halvdan',
    props: [
      Art.envRegionCandyDeco1,
      Art.envRegionCandyDeco2,
      Art.envRegionCandyDeco3,
      Art.envRegionCandyDeco4,
    ],
    facts: [
      'Delat med betyder att man delar lika. 12 ÷ 3 = 4, för 3 × 4 = 12.',
      'Delat med och gånger hör ihop som bästa vänner.',
      'Man kan aldrig dela med 0.',
    ],
  ),
  Planet(
    id: 'frac',
    name: 'Bråknebulosan',
    topicLabel: 'Bråk',
    symbol: '½',
    color: Color(0xFFFF5A6E),
    dark: Color(0xFFB83549),
    globe: Art.pltFractionNebulaGlobe,
    guard: 'Nova',
    guardArt: Art.chrGuardNovaHappy,
    robot: 'Bitsy',
    props: [
      Art.envRegionCandyDeco1,
      Art.envRegionCandyDeco2,
      Art.envRegionCandyDeco3,
      Art.envRegionCandyDeco4,
    ],
    facts: [
      'En bråkdel är en del av något helt. 1/2 är en av två lika stora delar.',
    ],
    subscription: true,
  ),
];

Planet planetById(String id) => planets.firstWhere((p) => p.id == id);
