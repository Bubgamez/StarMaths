import 'art.dart';

/// Suit colours the pilot can wear.
enum PilotSuit { orange, teal, gold, crew }

/// Optional helmet add-ons.
enum PilotHelmet { classic, catEars, antenna }

/// The art layers for one pilot look, back to front.
///
/// Every layer shares the same 360x390 canvas, so stack them with the same
/// size and position. This is the art pack's simple dress-up stack.
List<String> pilotLayers(PilotSuit suit, PilotHelmet helmet) => [
  if (suit == PilotSuit.crew) Art.chrPilotPartFloorGlowRed,
  switch (suit) {
    PilotSuit.orange => Art.chrPilotPartOutfitOrange,
    PilotSuit.teal => Art.chrPilotPartOutfitTeal,
    PilotSuit.gold => Art.chrPilotPartOutfitGold,
    PilotSuit.crew => Art.chrPilotPartOutfitCrew,
  },
  Art.chrPilotPartHeadComplete,
  ?switch (helmet) {
    PilotHelmet.classic => null,
    PilotHelmet.catEars => Art.chrPilotPartAddCatEars,
    PilotHelmet.antenna => Art.chrPilotPartAddAntenna,
  },
];
