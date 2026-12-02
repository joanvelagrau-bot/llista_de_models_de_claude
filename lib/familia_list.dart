import 'package:flutter/material.dart';

import 'familia_card.dart';
import 'modelo.dart';

// La lista de tarjetas de la pantalla principal.
class FamiliaList extends StatelessWidget {
  final List<Familia> familias;

  const FamiliaList(this.familias, {super.key});

  @override
  Widget build(BuildContext context) {
    // ListView.builder crea una tarjeta por cada familia de la lista
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: familias.length,
      itemBuilder: (context, index) {
        return FamiliaCard(familias[index]);
      },
    );
  }
}
