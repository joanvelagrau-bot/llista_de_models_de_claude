import 'dart:convert';

import 'package:flutter/services.dart';

// =====================================================================
// VERSION
// Una versión concreta de un modelo, por ejemplo "Claude Opus 5.5".
// =====================================================================
class Version {
  String version; // el número, por ejemplo "5.5"
  String nombre; // el nombre completo, por ejemplo "Claude Opus 5.5"
  int contexto; // cuántos tokens puede leer a la vez
  int salidaMaxima; // cuántos tokens puede escribir en una respuesta
  double precioEntrada; // dólares por cada millón de tokens que le envías
  double precioSalida; // dólares por cada millón de tokens que escribe él
  String nota; // un aviso extra (casi siempre está vacío)
  String url; // la página oficial de esta versión
  int calificacion; // la nota de 0 a 10 que le pone el usuario

  Version({
    required this.version,
    required this.nombre,
    required this.contexto,
    required this.salidaMaxima,
    required this.precioEntrada,
    required this.precioSalida,
    required this.nota,
    required this.url,
    required this.calificacion,
  });

  // Crea una Version a partir de un trozo del JSON.
  factory Version.fromJson(Map<String, dynamic> json) {
    return Version(
      version: json['version'],
      nombre: json['nombre'],
      contexto: json['contexto'],
      salidaMaxima: json['salidaMaxima'],
      // En el JSON hay precios sin decimales (5) y con decimales (0.1).
      // Dart los lee como int o como double, así que los paso todos a double.
      precioEntrada: json['precioEntrada'].toDouble(),
      precioSalida: json['precioSalida'].toDouble(),
      nota: json['nota'],
      url: json['url'],
      calificacion: json['calificacion'],
    );
  }

  // Esto sustituye a "tatooine": "4 $ / 20 $ por MTok"
  String textoPrecio() {
    return '${textoDolares(precioEntrada)} / ${textoDolares(precioSalida)} por MTok';
  }

  String textoContexto() {
    return textoTokens(contexto);
  }

  String textoSalida() {
    return textoTokens(salidaMaxima);
  }

  // Pasa un número de tokens a un texto corto.
  // 1000000 -> "1M tokens"     200000 -> "200K tokens"
  String textoTokens(int tokens) {
    if (tokens >= 1000000) {
      int millones = tokens ~/ 1000000; // ~/ es la división sin decimales
      return '${millones}M tokens';
    }
    int miles = tokens ~/ 1000;
    return '${miles}K tokens';
  }

  // Pasa un precio a texto con coma decimal.
  // 5.0 -> "5 $"     0.1 -> "0,10 $"
  String textoDolares(double precio) {
    String texto;
    if (precio == precio.roundToDouble()) {
      // No tiene decimales: lo escribo como número entero
      texto = precio.toInt().toString();
    } else {
      // Tiene decimales: lo escribo con dos
      texto = precio.toStringAsFixed(2);
    }
    // En España usamos coma, no punto
    texto = texto.replaceAll('.', ',');
    return '$texto \$'; // el \$ es para que salga el símbolo del dólar
  }
}

// =====================================================================
// SECCION
// Un apartado del texto "Sobre el modelo": un título y su explicación.
// =====================================================================
class Seccion {
  String titulo;
  String texto;

  Seccion({required this.titulo, required this.texto});

  factory Seccion.fromJson(Map<String, dynamic> json) {
    return Seccion(titulo: json['titulo'], texto: json['texto']);
  }
}

// =====================================================================
// FAMILIA
// Una familia de modelos (Haiku, Sonnet, Opus o Fable).
// Las versiones van de la más antigua a la más nueva.
// =====================================================================
class Familia {
  String familia; // "Haiku", "Sonnet", "Opus" o "Fable"
  String descripcion; // una frase corta
  String imagen; // ruta de la imagen, por ejemplo "assets/img/Opus.png"
  List<Version> versiones;
  List<Seccion> secciones;

  Familia({
    required this.familia,
    required this.descripcion,
    required this.imagen,
    required this.versiones,
    required this.secciones,
  });

  factory Familia.fromJson(Map<String, dynamic> json) {
    // Leo las versiones una por una y las voy guardando en la lista
    List<Version> versiones = [];
    List listaVersiones = json['versiones'];
    for (var trozo in listaVersiones) {
      versiones.add(Version.fromJson(trozo));
    }

    // Hago lo mismo con las secciones
    List<Seccion> secciones = [];
    List listaSecciones = json['secciones'];
    for (var trozo in listaSecciones) {
      secciones.add(Seccion.fromJson(trozo));
    }

    return Familia(
      familia: json['familia'],
      descripcion: json['descripcion'],
      imagen: json['imagen'],
      versiones: versiones,
      secciones: secciones,
    );
  }

  // La versión más nueva es la última de la lista.
  Version ultimaVersion() {
    return versiones[versiones.length - 1];
  }
}

// =====================================================================
// Lee el archivo assets/modelos.json y devuelve la lista de familias.
// Es "async" porque leer un archivo tarda un poco, y la app
// no se queda congelada mientras lo hace.
// =====================================================================
Future<List<Familia>> cargarFamilias() async {
  // 1. Leo el archivo entero como texto
  String texto = await rootBundle.loadString('assets/modelos.json');

  // 2. Convierto el texto en una lista de Dart
  List datos = jsonDecode(texto);

  // 3. Convierto cada elemento de la lista en una Familia
  List<Familia> familias = [];
  for (var dato in datos) {
    familias.add(Familia.fromJson(dato));
  }
  return familias;
}
