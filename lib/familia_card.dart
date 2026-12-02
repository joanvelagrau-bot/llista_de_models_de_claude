import 'package:flutter/material.dart';

import 'colores.dart';
import 'familia_detail_page.dart';
import 'imagen_familia.dart';
import 'modelo.dart';

// La tarjeta de una familia en la pantalla principal.
// Es StatefulWidget porque, al volver del detalle, se tiene que repintar
// por si he cambiado la calificación.
class FamiliaCard extends StatefulWidget {
  final Familia familia;

  const FamiliaCard(this.familia, {super.key});

  @override
  State<FamiliaCard> createState() {
    return _FamiliaCardState();
  }
}

class _FamiliaCardState extends State<FamiliaCard> {
  // Abre la pantalla de detalle de esta familia.
  Future<void> abrirDetalle() async {
    // "await" espera hasta que el usuario vuelva atrás
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return FamiliaDetailPage(widget.familia);
        },
      ),
    );

    // Ya he vuelto: repinto la tarjeta para que salga la nota nueva.
    // "mounted" comprueba que la tarjeta sigue en pantalla.
    if (mounted) {
      setState(() {});
    }
  }

  // La parte blanca de la tarjeta, con los textos.
  // Empieza 50 píxeles a la derecha para dejar sitio a la imagen redonda.
  Widget get tarjeta {
    Version ultima = widget.familia.ultimaVersion();
    Color color = colorDeFamilia(widget.familia.familia);

    return Positioned(
      left: 50,
      right: 0,
      top: 0,
      bottom: 0,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color, width: 2), // borde del color de la familia
        ),
        child: Padding(
          // 70 a la izquierda para que el texto no quede debajo de la imagen
          padding: const EdgeInsets.only(left: 70, right: 16, top: 12, bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Nombre de la familia
              Text(
                widget.familia.familia,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Descripción corta
              Text(
                widget.familia.descripcion,
                overflow: TextOverflow.ellipsis, // si no cabe, pone "..."
                style: const TextStyle(color: Colores.gris),
              ),
              // Precio de la versión más nueva
              Text(
                ultima.textoPrecio(),
                overflow: TextOverflow.ellipsis,
              ),
              // Calificación de la versión más nueva
              Row(
                children: [
                  Icon(Icons.star, color: color, size: 18),
                  Expanded(
                    child: Text(
                      ' ${ultima.calificacion}/10 · ${ultima.nombre}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // GestureDetector detecta el toque sin pintar ninguna sombra gris
    return GestureDetector(
      onTap: abrirDetalle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SizedBox(
          height: 130,
          // Stack pone las cosas una encima de otra:
          // primero la tarjeta y encima la imagen redonda.
          child: Stack(
            children: [
              tarjeta,
              Positioned(
                top: 15,
                left: 0,
                child: ImagenFamilia(widget.familia, 100),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
