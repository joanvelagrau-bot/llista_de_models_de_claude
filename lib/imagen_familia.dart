import 'package:flutter/material.dart';

import 'colores.dart';
import 'modelo.dart';

// La imagen redonda de cada familia.
// La uso en la tarjeta y en el detalle, por eso está en su propio archivo.
class ImagenFamilia extends StatelessWidget {
  final Familia familia;
  final double tamano;

  const ImagenFamilia(this.familia, this.tamano, {super.key});

  @override
  Widget build(BuildContext context) {
    // Hero hace que la imagen "vuele" de la tarjeta al detalle.
    // Para que funcione, las dos pantallas tienen que usar el mismo tag.
    return Hero(
      tag: familia.familia,
      child: Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          shape: BoxShape.circle, // la hace redonda
          border: Border.all(color: colorDeFamilia(familia.familia), width: 3),
          image: DecorationImage(
            image: AssetImage(familia.imagen),
            fit: BoxFit.cover, // rellena el círculo sin deformar la imagen
          ),
        ),
      ),
    );
  }
}
