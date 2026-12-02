import 'package:flutter/material.dart';

// Aquí guardo los colores que uso en toda la app.
// Así no tengo que repetir los números en cada pantalla
// y, si quiero cambiar un color, solo lo cambio aquí.
class Colores {
  static const Color fondo = Color(0xFFFAF9F5); // blanco roto (marfil)
  static const Color oscuro = Color(0xFF141413); // casi negro, para la barra de arriba
  static const Color principal = Color(0xFFD97757); // naranja terracota, el color de Claude
  static const Color claro = Color(0xFFE8E2D6); // beige (arena), para fondos suaves
  static const Color gris = Color(0xFF6B6A65); // para los textos menos importantes
}

// Devuelve el color de cada familia de modelos.
// Le paso el nombre ("Haiku", "Sonnet"...) y me da su color.
Color colorDeFamilia(String familia) {
  if (familia == 'Haiku') {
    return const Color(0xFF3E5C76); // azul, como la ola de su imagen
  }
  if (familia == 'Sonnet') {
    return const Color(0xFF8C3B4A); // granate, como la tinta de la pluma
  }
  if (familia == 'Opus') {
    return const Color(0xFFD97757); // terracota
  }
  if (familia == 'Fable') {
    return const Color(0xFFB8862B); // dorado, como el sol de la mariposa
  }

  // Si llega un nombre que no conozco, uso el color principal.
  return Colores.principal;
}
