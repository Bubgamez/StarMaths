/// The three mini-games on every planet surface.
enum Minigame {
  meteor(
    'Meteorregn',
    '☄️',
    'Tryck på meteoren med rätt svar innan den landar.',
  ),
  memory(
    'Minnesjakten',
    '🃏',
    'Vänd två kort i taget. Hitta uppgiften och svaret som hör ihop.',
  ),
  tower(
    'Tornbygget',
    '🧱',
    'Svara på så många du hinner. Varje rätt svar bygger tornet högre.',
  );

  const Minigame(this.label, this.icon, this.howTo);

  final String label;
  final String icon;
  final String howTo;
}
