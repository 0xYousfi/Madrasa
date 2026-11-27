import 'package:flutter/material.dart';

/// Les cinq univers de l'appli.
class Universe {
  const Universe({
    required this.id,
    required this.label,
    required this.overline,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String id;
  final String label;
  final String overline;
  final IconData icon;
  final Color bg;
  final Color fg;
}

const universes = <Universe>[
  Universe(
    id: 'bon_caractere',
    label: 'Le Bon Caractère',
    overline: 'LE BON CARACTÈRE',
    icon: Icons.favorite_border_rounded,
    bg: Color(0xFFFFE3E3),
    fg: Color(0xFFB4232A),
  ),
  Universe(
    id: 'sira',
    label: 'Le Chemin du Prophète ﷺ',
    overline: 'LE CHEMIN DU PROPHÈTE ﷺ',
    icon: Icons.route_rounded,
    bg: Color(0xFFE1EEFF),
    fg: Color(0xFF1F4E8C),
  ),
  Universe(
    id: 'coran',
    label: 'Les Histoires du Coran',
    overline: 'LES HISTOIRES DU CORAN',
    icon: Icons.menu_book_rounded,
    bg: Color(0xFFEFE6FF),
    fg: Color(0xFF5B3A9E),
  ),
  Universe(
    id: 'pratique',
    label: 'Ma Pratique',
    overline: 'MA PRATIQUE',
    icon: Icons.water_drop_outlined,
    bg: Color(0xFFDDF3F1),
    fg: Color(0xFF0F6B63),
  ),
  Universe(
    id: 'arabe',
    label: 'Mon Arabe',
    overline: 'MON ARABE',
    icon: Icons.translate_rounded,
    bg: Color(0xFFFFEBD9),
    fg: Color(0xFF9A4A0B),
  ),
];

Universe universeById(String id) =>
    universes.firstWhere((u) => u.id == id, orElse: () => universes.first);
